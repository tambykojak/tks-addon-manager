FROM public.ecr.aws/k0i0n2g5/cursorenvironments/universal:default-8e764ce

# The image ends as ubuntu. The desktop config is written under /etc.
USER root

# Solid desktop color from the repository name. See xfce4-desktop.xml.
COPY xfce4-desktop.xml /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml

USER ubuntu
WORKDIR /home/ubuntu
