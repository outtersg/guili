#!/bin/sh
# Copyright (c) 2026 Guillaume Outters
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
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.

preoutils()
{
	# Dossier de construction: constr plutôt que build, car certains bidules des projets glib / pango / cairo ont un dossier de scripts nommé build.
	case "$via" in
		meson*)
			prerequis="$via ninja \\ $prerequis"
			configurer=mesonner
			construire="ninja -C constr"
			;;
		cmake*)
			prerequis="$via \\ $prerequis"
			configurer=configurerCMake
			construire="make -C constr"
			;;
		make*|autoconf*|"")
			prerequis="autoconf automake m4 libtool $via \\ $prerequis"
			configurer=autoconfer
			construire=make
			;;
	esac
	config="$configurer"
	constr="$construire"
	installer="sudoku $construire install"
}

mesonner()
{
	case "$*" in *--prefix=*) true ;; *) set -- "$@" --prefix="$dest" ;; esac
	meson setup constr --buildtype=release $OPTIONS_MESON "$@"
}

configurerCMake()
{
	local dest="$dest" p
	for p in "$@"
	do
		case "$p" in --prefix=*) dest="`echo "$p" | cut -d = -f 2-`" ;; esac
	done
	# À FAIRE: il existe une option --config qui semble-t-il est une façon plus propre d'écrire -DCMAKE_INSTALL_PREFIX.
	cmake -B constr -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$dest" $OPTIONS_CMAKE
}

autoconfer()
{
	case "$*" in *--prefix=*) true ;; *) set -- "$@" --prefix="$dest" ;; esac
	#   Mais attention, chaque logiciel a sa façon de faire: avoir quelque chose d'assez universel, et ceux qui sortent vraiment trop du lot n'ont qu'à surcharger autoconfer().
	if [ ! -f configure ]
	then
		if [ -f autogen.sh ]
		then
			./autogen.sh
		else
			autoreconf -f -i -W all
		fi
	fi
	./configure $OPTIONS_CONF "$@"
}
