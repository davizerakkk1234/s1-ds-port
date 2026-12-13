#---------------------------------------------------------------------------------
.SUFFIXES:
#---------------------------------------------------------------------------------

ifeq ($(strip $(DEVKITARM)),)
$(error "Por favor, defina DEVKITARM no ambiente. export DEVKITARM=<caminho para>devkitARM")
endif

include $(DEVKITARM)/ds_rules

#---------------------------------------------------------------------------------
# Nome do arquivo final (.nds) e pastas base
#---------------------------------------------------------------------------------
TARGET		:=	sonic1_ds
BUILD		:=	build
DATA		:=	data

# Busca automaticamente a pasta source e todas as suas subpastas
SOURCES		:=	$(shell find source -type d 2>/dev/null)
INCLUDES	:=	$(shell find include -type d 2>/dev/null)

#---------------------------------------------------------------------------------
# Opções de compilação (C e C++)
#---------------------------------------------------------------------------------
ARCH		:=	-mthumb -mthumb-interwork

CFLAGS		:=	-g -Wall -O2 \
				-march=armv5te -mtune=arm946e-s -fomit-frame-pointer \
				-ffast-math \
				$(ARCH)

CFLAGS		+=	$(INCLUDE) -DARM9
CXXFLAGS	:=	$(CFLAGS) -fno-rtti -fno-exceptions

ASFLAGS		:=	-g $(ARCH)
LDFLAGS		=	-specs=ds_arm9.specs -g $(ARCH) -Wl,-Map,$(notdir $*.map)

#---------------------------------------------------------------------------------
# Bibliotecas do Nintendo DS (libnds e libfat)
#---------------------------------------------------------------------------------
LIBS		:=	-lfat -lnds9
LIBDIRS		:=	$(LIBNDS)

#---------------------------------------------------------------------------------
# Regra principal (executada na pasta raiz)
#---------------------------------------------------------------------------------
ifneq ($(BUILD),$(notdir $(CURDIR)))

export OUTPUT	:=	$(CURDIR)/$(TARGET)
export TOPDIR	:=	$(CURDIR)

export VPATH	:=	$(foreach dir,$(SOURCES),$(CURDIR)/$(dir)) \
					$(foreach dir,$(DATA),$(CURDIR)/$(dir))

export DEPSDIR	:=	$(CURDIR)/$(BUILD)

CFILES		:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.c)))
CPPFILES	:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.cpp)))
SFILES		:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.s)))
BINFILES	:=	$(foreach dir,$(DATA),$(notdir $(wildcard $(dir)/*.bin)))

# Define o linker (usa g++ se houver C++, ou gcc se for apenas C)
ifeq ($(strip $(CPPFILES)),)
	export LD	:=	$(CC)
else
	export LD	:=	$(CXX)
endif

export OFILES_BIN		:=	$(addsuffix .o,$(BINFILES))
export OFILES_SOURCES	:=	$(CPPFILES:.cpp=.o) $(CFILES:.c=.o) $(SFILES:.s=.o)
export OFILES 			:=	$(OFILES_BIN) $(OFILES_SOURCES)

export HFILES_BIN		:=	$(addsuffix .h,$(subst .,_,$(BINFILES)))

export INCLUDE	:=	$(foreach dir,$(INCLUDES),-I$(CURDIR)/$(dir)) \
					$(foreach dir,$(LIBDIRS),-I$(dir)/include) \
					-I$(CURDIR)/$(BUILD)

export LIBPATHS	:=	$(foreach dir,$(LIBDIRS),-L$(dir)/lib)

.PHONY: $(BUILD) clean all

all: $(BUILD)

$(BUILD):
	@[ -d $@ ] || mkdir -p $@
	@$(MAKE) --no-print-directory -C $(BUILD) -f $(CURDIR)/Makefile

clean:
	@echo Limpando arquivos de build...
	@rm -fr $(BUILD) $(TARGET).elf $(TARGET).nds

#---------------------------------------------------------------------------------
# Regras internas de compilação (executadas dentro da pasta build/)
#---------------------------------------------------------------------------------
else

DEPENDS	:=	$(OFILES:.o=.d)

all	:	$(OUTPUT).nds

$(OUTPUT).nds	:	$(OUTPUT).elf
$(OUTPUT).elf	:	$(OFILES)

%.bin.o	%_bin.h :	%.bin
	@echo Convertendo binario: $(notdir $<)
	@$(bin2o)

-include $(DEPENDS)

endif
