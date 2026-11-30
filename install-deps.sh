#!/bin/bash

# Copyright (C) 2018 Stephen Farrell, stephen.farrell@cs.tcd.ie
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in
# all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
# THE SOFTWARE.

#set -x

startdir=`/bin/pwd`

# this script will install the various bits'n'pieces needed to get this
# survey stuff working
# kinda loosely tested on a relatively clean ubuntu 16.04 - YMMV

# This assumes you're a sudoer and likely works better if you don't have
# to constantly enter the sudo password

# This isn't efficiently idempotent - it'll redo the lot each time

# There's a bit of difference between Ubuntu and debian. This is maybe
# not a perfect way to detect that but we'll try it. We don't have all
# this worked out for other distros.

# this'll be zero on debian, >0 on Ubuntu
isubuntu=$(lsb_release -a | grep -c "Ubuntu")

# start out in good state
sudo apt-get update
sudo apt-get -y upgrade

# maybe we got this script some weird way...
sudo apt-get -y install git unzip
if [ ! -d $HOME/code ]
then
	mkdir -p $HOME/code
fi
if [ ! -d $HOME/code/surveys ]
then
	cd $HOME/code
	git clone https://github.com/sftcd/surveys
else
	# may as well do an update
	cd $HOME/code/surveys
	git pull
fi

# make a place for stuff..
for subdir in runs IE EE
do
	if [ ! -d $HOME/data/smtp/$subdir ]
	then
		mkdir -p $HOME/data/smtp/$subdir
	fi
done

# zmap is an install
# sudo apt-get -y install zmap
# ...or you probably need to build from source as the
# ubuntu 24.04 install is v2.1.1 and that uses the
# whitelist/blacklist terms rather than allowlist/blocklist
# which our scripts now use 
echo "You should build zmap from source - see https://github.com/zmap/zmap/blob/main/INSTALL.md"

# maxmind - enough to just use our update tool
./mm_update.sh

# install python & pip
sudo apt-get -y install python3 python3-pip

# install finddup - needed for fp2cert.sh
sudo apt install perforate

sudo -H  apt -y install  python3-testresources
sudo -H  apt -y install  python3-geoip2
sudo -H  apt -y install  python3-graphviz
sudo -H  apt -y install  python3-dateutil
sudo -H  apt -y install  python3-jsonpickle
if [[ "$isubuntu" != "0" ]]
then
    sudo -H  apt -y install  python3-pympler
fi
sudo -H  apt -y install  python3-netaddr
sudo -H  apt -y install  python3-cryptography
sudo -H  apt -y install  python3-wordcloud
sudo -H  apt -y install  python3-plotly
sudo -H  apt -y install  python3-networkx
sudo -H  apt -y install  python3-scipy


if [[ "$isubuntu" == "0" ]]
then
    pip3 install --break-system-packages pympler
fi

# better get wget
sudo apt-get -y install wget

if [ ! -d /usr/lib/go-1.27 ]
then
mkdir -p $HOME/code/golang
	cd $HOME/code/golang
	# GOTARBALL=go1.25.0.linux-amd64.tar.gz
	# GOURL=https://dl.google.com/go/$GOTARBALL
	GOURL=https://go.dev/dl/go1.27.4.linux-amd64.tar.gz
	wget $GOURL
	tar xzvf $GOTARBALL
	sudo mv go /usr/lib/go-1.27
	sudo ln -sf /usr/lib/go-1.27 /usr/lib/go
	sudo ln -sf /usr/lib/go-1.27/bin/go /usr/bin/go

	# add GOPATH to .bashrc
	donealready=`grep GOPATH $HOME/.bashrc`
	if [[ "$donealready" == "" ]]
	then
		echo "export GOPATH=$HOME/go" >>$HOME/.bashrc
	fi

	export GOPATH=$HOME/go

fi

# add zdns
go install github.com/zmap/zdns/v2@latest
# put go bin on PATH
export PATH=$PATH:$HOME/go/bin
# add zgrab2
cd $HOME/code/
git clone https://github.com/zmap/zgrab2.git
cd zgrab2
make
# install locally to $HOME/go/bin - the sudo version
# of this doesn't do the right thing on Debian
make install


# get ciphersuite stuff
# this needs a substantive revisit - things have changed since 2018 due to
# TLSv1.3 and PQ
# cd $HOME/code/surveys/clustertools
# if [ ! -f mapping-rfc.txt ]
# then
	# echo "Getting TLS ciphersuite names"
	# wget https://testssl.sh/etc/cipher-mapping.txt
# fi

# clean up
cd $starddir
echo "Done! (I hope:-)"
