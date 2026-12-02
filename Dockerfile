FROM public.ecr.aws/nginx/nginx:alpine

RUN echo "Signed container running successfully!" > /usr/share/nginx/html/index.html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
