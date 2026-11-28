package com.watchly.soap;

import jakarta.xml.ws.Endpoint;

public class SoapServer {
    public static void main(String[] args) {
        String url = "http://localhost:8081/statistiques";
        Endpoint.publish(url, new StatistiquesFilms());
        System.out.println("SOAP pret. WSDL : " + url + "?wsdl");
    }
}