# =============================================================================
# mock-services-demo — Makefile
# Usar:  ./configure.sh    (primera vez: descarga la biblioteca)
#        make              (compila todo)
#        make rest_example (solo uno)
#        make clean        (limpia objetos y binarios)
# =============================================================================

# ---- Compiler & flags ----
CXX      ?= g++
CXXFLAGS ?= -std=c++11 -Wall -Wextra -pedantic -O2

# ---- Directory structure ----
BUILD_DIR ?= build
BIN_DIR   ?= bin
LIB_DIR   ?= lib/mock-services

# ---- Static library paths ----
MOCK_LIB     := $(LIB_DIR)/lib/libmock-services.a
PUGIXML_LIB  := $(LIB_DIR)/lib/libpugixml.a
MOCK_INCLUDE := $(LIB_DIR)/include

# ---- SFTP support (auto-detect) ----
# Si libssh.a está presente, se asume soporte SFTP.
# Forzar desactivación: make MOCK_SERVICES_ENABLE_SFTP=OFF
LIBSSH_LIB   := $(LIB_DIR)/lib/libssh.a
MBEDTLS_LIBS := $(LIB_DIR)/lib/libmbedtls.a $(LIB_DIR)/lib/libmbedx509.a \
                $(LIB_DIR)/lib/libmbedcrypto.a \
                $(LIB_DIR)/lib/libeverest.a $(LIB_DIR)/lib/libp256m.a

ifeq ($(MOCK_SERVICES_ENABLE_SFTP),OFF)
    _SFTP_AVAILABLE :=
else
    _SFTP_AVAILABLE := $(wildcard $(LIBSSH_LIB))
endif

ifneq ($(_SFTP_AVAILABLE),)
    EXAMPLES  := rest_example soap_example ftp_example mqtt_example sftp_example
    SFTP_LIBS := $(LIBSSH_LIB) $(MBEDTLS_LIBS)
else
    EXAMPLES  := rest_example soap_example ftp_example mqtt_example
    SFTP_LIBS :=
endif

# Each example: $(BUILD_DIR)/<name>.o  ->  $(BIN_DIR)/<name>
OBJECTS   := $(addprefix $(BUILD_DIR)/, $(addsuffix .o, $(EXAMPLES)))
TARGETS   := $(addprefix $(BIN_DIR)/, $(EXAMPLES))

# ---- Include paths ----
CXXFLAGS += -I$(MOCK_INCLUDE) -I$(MOCK_INCLUDE)/httplib

# ---- Linker flags ----
# Orden: los que USAN van primero, los que DEFINEN después
LDFLAGS ?= -s
LDLIBS  := $(MOCK_LIB) $(PUGIXML_LIB) $(SFTP_LIBS) -lpthread

# Preservar objetos intermedios (no borrarlos después de linkear)
.SECONDARY: $(OBJECTS)

# ---- Phony rules ----
.PHONY: all clean

all: $(BUILD_DIR) $(BIN_DIR) $(TARGETS)

# ---- Ensure output directories exist ----
$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BIN_DIR):
	mkdir -p $(BIN_DIR)

# ---- Compile each example source to object file ----
$(BUILD_DIR)/%.o: %.cpp | $(BUILD_DIR)
	@echo "  CXX    $< -> $@"
	$(CXX) $(CXXFLAGS) -c $< -o $@

# ---- Link each example binary ----
$(BIN_DIR)/%: $(BUILD_DIR)/%.o $(MOCK_LIB) $(PUGIXML_LIB) | $(BIN_DIR)
	@echo "  LINK   $@"
	$(CXX) $(LDFLAGS) $< $(LDLIBS) -o $@

# ---- Clean ----
clean:
	rm -rf $(BUILD_DIR)/*.o $(BIN_DIR)/*

# ---- Individual example targets (convenience) ----
rest_example soap_example ftp_example mqtt_example sftp_example: %: $(BIN_DIR)/%
