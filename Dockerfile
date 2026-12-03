#FROM  --platform=linux/amd64 centos:centos7
FROM  --platform=linux/amd64 almalinux:9
#FROM --platform=linux/amd64 centos/python-38-centos7
# Update packages and install tools 
#USER root

# Update packages and install necessary tools
RUN dnf update -y \
    && dnf install -y iputils unzip java-11-openjdk java-11-openjdk-devel wget python3-pip\
    && dnf clean all \
    && rm -rf /var/cache/dnf

# Install Python 3.8 (if not already available in the base image)
#RUN python3 -m pip install --upgrade pip \
#    && python3 -m pip install configobj

# Switch back to the default user
# install dependencies
COPY requirements ./requirements

RUN python3 -m pip install --no-cache-dir -r requirements/docker.txt

COPY caenlib /usr/app/caenlib 
WORKDIR /usr/app/caenlib/
RUN tar -xzf CAENHVWrapper-6.3.tgz
RUN rm CAENHVWrapper-6.3.tgz

#RUN unzip CAEN_HVPSS_ChannelsController.zip
#RUN rm CAEN_HVPSS_ChannelsController.zip

WORKDIR /usr/app/caenlib/CAENHVWrapper-6.3/
RUN pwd && ls

RUN ./install.sh
RUN rm *.txt
RUN rm -rf HVWrapperDemo/
RUN pwd && ls

RUN ln -s /usr/lib64/libcaenhvwrapper.so /usr/lib64/libCAENHVWrapper.so

WORKDIR /usr/lib
CMD pwd && ls
RUN ldconfig -l libcaenhvwrapper.so.6.3
RUN export LD_LIBRARY_PATH=/usr/lib64:$LD_LIBRARY_PATH
RUN python3 -m pip install caen-libs

#USER 1001 
WORKDIR /usr/app
COPY py-caen-libs ./py-caen-libs 
WORKDIR /usr/app/py-caen-libs/