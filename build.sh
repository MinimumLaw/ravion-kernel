#!/bin/sh

export ARCH=arm
# Forlinx OKI113i-S (with FET113i-S module)
export DTBS="${DTBS} allwinner/sun8i-t113i-forlinx-ok113i-s.dtb"

if [ -z ${DEFCONFIG} ]; then
    export DEFCONFIG=oki113i_defconfig
fi
if [ -z ${CROSS_COMPILE} ]; then
    export CROSS_COMPILE=arm-linux-gnueabihf-
fi
if [ -z ${ROOT_FS_PATH} ]; then
    export ROOT_FS_PATH=/cimc/root/colibri-imx6
fi;
if [ -z ${TFTP_FS_PATH} ]; then
    export TFTP_FS_PATH=/cimc/exporttftp
fi

export DEF_TARGET="zImage modules ${DTBS}"
export DEF_ARGS="-j `cat /proc/cpuinfo | grep processor | wc -l` ARCH=${ARCH} CROSS_COMPILE=${CROSS_COMPILE} \
INSTALL_MOD_PATH=${ROOT_FS_PATH}"
export SUDO=sudo

if [ -z "$*" ]; then
    [ -f .config ] || make ${DEF_ARGS} ${DEFCONFIG}
    make ${DEF_ARGS} ${DEF_TARGET}
    echo -n Cleanup old modules...
    ${SUDO} rm -rf ${ROOT_FS_PATH}/lib/modules/* && echo OK || echo FAIL
    ${SUDO} make ${DEF_ARGS} modules_install
    echo install kernel into rootfs and tftp
    ${SUDO} cp -f arch/${ARCH}/boot/zImage ${ROOT_FS_PATH}/boot/zImage
    ${SUDO} cp -f arch/${ARCH}/boot/zImage ${TFTP_FS_PATH}/boot/zImage
    for i in ${DTBS}; do
	${SUDO} cp -f arch/${ARCH}/boot/dts/${i} ${ROOT_FS_PATH}/boot/
	${SUDO} cp -f arch/${ARCH}/boot/dts/${i} ${TFTP_FS_PATH}/boot/
    done
else
    make ${DEF_ARGS} $*
fi
