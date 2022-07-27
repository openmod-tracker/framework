#!/bin/bash
basedir=$(pwd)

user=$(whoami)
gamsver=38

# If gams is not found - can be either C or D drive,
# findthisgams opens up a new window which has to be confirmed
# export PATH=/c/GAMS/$gamsver:$PATH
# $(dirname $(which gams))/findthisgams.exe

# If mamba is not found
# export PATH=$PATH:/c/Users/$user/AppData/Local
# export PATH=$PATH:/c/Users/$user/AppData/Local/mambaforge

# If conda is not found - first location to search for
# export PATH=$PATH:/c/Users/$user/Anaconda3/
# export PATH=$PATH:/c/Users/$user/Anaconda3/bin
# export PATH=$PATH:/c/Users/$user/Anaconda3/Scripts
# export PATH=$PATH:/c/Users/$user/Anaconda3/Library/bin

# If conda is not found - second location to search for
export PATH=$PATH:/c/Users/$user/AppData/Local/miniforge3/
export PATH=$PATH:/c/Users/$user/AppData/Local/miniforge3/bin
export PATH=$PATH:/c/Users/$user/AppData/Local/miniforge3/Scripts
export PATH=$PATH:/c/Users/$user/AppData/Local/miniforge3/Library/bin

# Check for GAMS and mamba installations
if command -v gams; then
  echo "# GAMS installation found - continuing"
  gamsdir=$(dirname $(which gams))
  if [ -f "$gamsdir/gamslice.txt" ]; then
    echo "# GAMS license found - continuing"
  else
    echo "# Setting up GAMS license"
    cp gamslice.txt $gamsdir/.
  fi
else
  echo "# GAMS installation not found - aborting"
  exit 1
fi

if command -v mamba; then
  echo "# Mambaforge installation found - continuing"
  pakman="mamba"
else
  if command -v conda; then
    echo "# Anaconda installation found - continuing"
    pakman="conda"
  else
    echo "# Neither Mambaforge nor Anaconda installation found - aborting"
    exit 1
  fi
fi

# Clone the REMix framework
if [ -d "framework" ]; then
  echo "# Found existing framework folder - skipping git clone"
else
  git clone -b main https://gitlab.com/dlr-ve/remix/framework.git
  if [ $? -ne 0 ]; then
    echo "# Error in fetching the REMix framework"
	exit 1
  fi
fi

# Setup the Python environment
if { conda env list | grep 'remix-env'; } >/dev/null 2>&1; then
  echo "# Found existing remix-env environment - skipping creation"
  eval "$(conda shell.bash hook)"
  conda activate remix-env
  pythondir=$(dirname $(which python))
  pythondirwin=$(echo $pythondir | sed -e 's/^\///' -e 's/\//\\/g' -e 's/\\/:\\/')
else
  cd framework/install
  echo "# No remix environment found - starting setup"
  echo "# Creating Python environment"
  $pakman env create -f remix-env.yaml
  eval "$(conda shell.bash hook)"
  conda activate remix-env
  pythondir=$(dirname $(which python))
  pythondirwin=$(echo $pythondir | sed -e 's/^\///' -e 's/\//\\/g' -e 's/\\/:\\/')
  
  # Setup the GAMS bindings
  echo "# Setting up GAMS Python bindings"
  cd $gamsdir/apifiles/Python/api_39
  set SETUPTOOLS_USE_DISTUTILS=stdlib
  python setup.py install
  cp -r $gamsdir/apifiles/Python/api_39/build/lib/* $pythondir/Lib/.
  
  # Setup the GAMS embedded code config
  cd $gamsdir
  echo "# Setting up GAMS embedded code config"
  echo "environmentVariables:" > gamsconfig.yaml
  echo "  - GMSPYTHONLIB:" >> gamsconfig.yaml
  echo "      value: ${pythondirwin}\python39.dll" >> gamsconfig.yaml
fi

# Running REMix testcase
echo "# Running REMix testcase ..."
cd $basedir/framework
gams run_remix.gms --scendir=testing/transport/ieee_dcopf/data/ --debug=1

if [ $? -ne 0 ]; then
  echo "# ... error during running the REMix framework"
else
  echo "# ... REMix testcase successful!"
fi
