# download_build_run.sh
# Author: Shuichiro Endo

#!/bin/bash

set -eu

TMP_EPLUSVIEWER_DIR=/tmp/eplusviewer

# https://jdk.java.net/26/
OPENJDK_DOWNLOAD_URL=https://download.java.net/java/GA/jdk26.0.2.1/3b8e6c7ec6274148a7aa15e7e7dfb53c/1/GPL/openjdk-26.0.2.1_linux-x64_bin.tar.gz
OPENJDK_FILENAME=openjdk.tar.gz
OPENJDK_DIR=$TMP_EPLUSVIEWER_DIR/jdk-26.0.2.1
OPENJDK_FILE_PATH=$TMP_EPLUSVIEWER_DIR/$OPENJDK_FILENAME
OPENJDK_BIN_DIR=$OPENJDK_DIR/bin

# https://openjfx.io/openjfx-docs/
# https://gluonhq.com/products/javafx/
OPENJFX_DOWNLOAD_URL=https://download2.gluonhq.com/openjfx/26.0.2/openjfx-26.0.2_linux-x64_bin-sdk.zip
OPENJFX_FILENAME=openjfx.zip
OPENJFX_FILE_PATH=$TMP_EPLUSVIEWER_DIR/$OPENJFX_FILENAME
OPENJFX_DIR=$TMP_EPLUSVIEWER_DIR/javafx-sdk-26.0.2
OPENJFX_LIB_DIR=$OPENJFX_DIR/lib

# https://github.com/shuichiro-endo/eplusviewer
EPLUSVIEWER_DOWNLOAD_URL=https://github.com/shuichiro-endo/eplusviewer/archive/refs/heads/master.zip
EPLUSVIEWER_FILENAME=eplusviewer.zip
EPLUSVIEWER_FILE_PATH=$TMP_EPLUSVIEWER_DIR/$EPLUSVIEWER_FILENAME
EPLUSVIEWER_DIR=$TMP_EPLUSVIEWER_DIR/eplusviewer-master
EPLUSVIEWER_BUILD_PATH=$EPLUSVIEWER_DIR/src/UTF8_LF


# make /tmp/eplusviewer directory
if [ ! -d $TMP_EPLUSVIEWER_DIR ]; then
    mkdir $TMP_EPLUSVIEWER_DIR
fi

cd $TMP_EPLUSVIEWER_DIR


# download openjdk
if [ ! -d $OPENJDK_DIR ]; then
    wget -P $TMP_EPLUSVIEWER_DIR -O $OPENJDK_FILENAME $OPENJDK_DOWNLOAD_URL

    if [ ! -e $OPENJDK_FILE_PATH ]; then
        echo "$OPENJDK_FILE_PATH not found"
        exit
    fi

    tar -zxvf $OPENJDK_FILE_PATH -C $TMP_EPLUSVIEWER_DIR

    if [ ! -d $OPENJDK_DIR ]; then
        echo "$OPENJDK_DIR not found"
        exit
    fi

    PATH=$OPENJDK_BIN_DIR:$PATH

    echo "PATH=$PATH"
    echo ""

    java --version
    echo ""
else
    PATH=$OPENJDK_BIN_DIR:$PATH

    echo "PATH=$PATH"
    echo ""

    java --version
    echo ""
fi


# download openjfx
if [ ! -d $OPENJFX_DIR ]; then
    wget -P $TMP_EPLUSVIEWER_DIR -O $OPENJFX_FILENAME $OPENJFX_DOWNLOAD_URL

    if [ ! -e $OPENJFX_FILE_PATH ]; then
        echo "$OPENJFX_FILE_PATH not found"
        exit
    fi

    unzip $OPENJFX_FILE_PATH -d $TMP_EPLUSVIEWER_DIR

    if [ ! -d $OPENJFX_DIR ]; then
        echo "$OPENJFX_DIR not found"
        exit
    fi
fi


# download and build eplusviewer
if [ ! -d $EPLUSVIEWER_DIR ]; then
    wget -P $TMP_EPLUSVIEWER_DIR -O $EPLUSVIEWER_FILENAME $EPLUSVIEWER_DOWNLOAD_URL

    if [ ! -e $EPLUSVIEWER_FILE_PATH ]; then
        echo "$EPLUSVIEWER_FILE_PATH not found"
        exit
    fi

    unzip $EPLUSVIEWER_FILE_PATH -d $TMP_EPLUSVIEWER_DIR

    if [ ! -d $EPLUSVIEWER_DIR ]; then
        echo "$EPLUSVIEWER_DIR not found"
        exit
    fi

    cd $EPLUSVIEWER_BUILD_PATH

    javac -Xlint:deprecation --module-path $OPENJFX_LIB_DIR --add-modules javafx.controls,javafx.fxml myproject/application/eplusviewer/Main.java myproject/application/eplusviewer/ApplicationController.java myproject/application/eplusviewer/BinTableRecord.java myproject/application/eplusviewer/DisasmController.java myproject/application/eplusviewer/DumpController.java myproject/application/eplusviewer/DumpTableRecord.java myproject/application/eplusviewer/EPlusViewerTreeTableRecord.java myproject/application/eplusviewer/ProgramHeader.java myproject/application/eplusviewer/SectionHeader.java myproject/application/eplusviewer/SLEB128Result.java myproject/application/eplusviewer/ULEB128Result.java

    java --module-path $OPENJFX_LIB_DIR --add-modules javafx.controls,javafx.fxml myproject.application.eplusviewer.Main
else
    cd $EPLUSVIEWER_BUILD_PATH

    java --module-path $OPENJFX_LIB_DIR --add-modules javafx.controls,javafx.fxml myproject.application.eplusviewer.Main
fi

