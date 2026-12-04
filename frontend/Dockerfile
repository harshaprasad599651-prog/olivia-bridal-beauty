FROM node:22 AS build

WORKDIR /app

COPY package*.json ./

RUN npm install

COPY . .

RUN npm run build


FROM nginx:alpine

# Where nginx forwards /api/ requests. Overridden on Azure by Terraform.
ENV BACKEND_URL=http://backend:5000

COPY --from=build /app/dist /usr/share/nginx/html

# The nginx image renders /etc/nginx/templates/*.template into conf.d at startup.
COPY nginx.conf.template /etc/nginx/templates/default.conf.template

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
