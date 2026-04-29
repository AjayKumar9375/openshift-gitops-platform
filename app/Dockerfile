FROM node:20-alpine

WORKDIR /opt/app-root/src

ENV NODE_ENV=production \
    PORT=8080

COPY package*.json ./
RUN npm install --omit=dev && npm cache clean --force

COPY server.js ./

# OpenShift assigns a random non-root UID. Group 0 permissions keep the image OpenShift-friendly.
RUN chgrp -R 0 /opt/app-root/src && chmod -R g=u /opt/app-root/src

EXPOSE 8080

USER 1001

CMD ["npm", "start"]
