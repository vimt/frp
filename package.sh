#!/bin/sh
set -e

# compile for version
make
if [ $? -ne 0 ]; then
    echo "make error"
    exit 1
fi

data_version=`./bin/datas --version`
echo "build version: $data_version"

# cross_compiles
make -f ./Makefile.cross-compiles

rm -rf ./release/packages
mkdir -p ./release/packages

os_all='linux windows darwin freebsd android'
arch_all='386 amd64 arm arm64 mips64 mips64le mips mipsle riscv64 loong64'
extra_all='_ hf'

cd ./release

for os in $os_all; do
    for arch in $arch_all; do
        for extra in $extra_all; do
            suffix="${os}_${arch}"
            if [ "x${extra}" != x"_" ]; then
                suffix="${os}_${arch}_${extra}"
            fi
            data_dir_name="data_${data_version}_${suffix}"
            data_path="./packages/data_${data_version}_${suffix}"

            if [ "x${os}" = x"windows" ]; then
                if [ ! -f "./datac_${os}_${arch}.exe" ]; then
                    continue
                fi
                if [ ! -f "./datas_${os}_${arch}.exe" ]; then
                    continue
                fi
                mkdir ${data_path}
                mv ./datac_${os}_${arch}.exe ${data_path}/datac.exe
                mv ./datas_${os}_${arch}.exe ${data_path}/datas.exe
            else
                if [ ! -f "./datac_${suffix}" ]; then
                    continue
                fi
                if [ ! -f "./datas_${suffix}" ]; then
                    continue
                fi
                mkdir ${data_path}
                mv ./datac_${suffix} ${data_path}/datac
                mv ./datas_${suffix} ${data_path}/datas
            fi  
            cp ../LICENSE ${data_path}
            cp -f ../conf/datac.toml ${data_path}
            cp -f ../conf/datas.toml ${data_path}

            # packages
            cd ./packages
            if [ "x${os}" = x"windows" ]; then
                zip -rq ${data_dir_name}.zip ${data_dir_name}
            else
                tar -zcf ${data_dir_name}.tar.gz ${data_dir_name}
            fi  
            cd ..
            rm -rf ${data_path}
        done
    done
done

cd -
