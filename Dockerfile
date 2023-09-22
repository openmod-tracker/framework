FROM gams/gams

WORKDIR /

COPY . framework/

RUN apt-get update && apt-get install -y git python3-pip
RUN pip install --break-system-packages gams framework/ --find-links /gams/api/python/bdist

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/gams

