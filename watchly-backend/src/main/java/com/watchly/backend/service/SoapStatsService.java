package com.watchly.backend.service;

import com.watchly.backend.dto.StatsResponse;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.server.ResponseStatusException;
import org.w3c.dom.Document;
import org.xml.sax.InputSource;

import javax.xml.parsers.DocumentBuilderFactory;
import java.io.StringReader;

@Service
public class SoapStatsService {

    private final RestClient client = RestClient.create();
    private final String url;

    public SoapStatsService(@Value("${soap.url}") String url) {
        this.url = url;
    }

    public StatsResponse statsFor(String userId) {
        Document moyenne = call("noteMoyenne", userId);
        Document repartition = call("repartitionParStatut", userId);
        return new StatsResponse(
                Double.parseDouble(text(moyenne, "noteMoyenne")),
                Integer.parseInt(text(repartition, "avoir")),
                Integer.parseInt(text(repartition, "encours")),
                Integer.parseInt(text(repartition, "vu")));
    }

    private Document call(String operation, String userId) {
        String envelope = """
                <soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:soap="http://watchly.com/soap">
                  <soapenv:Header/>
                  <soapenv:Body>
                    <soap:%s><idUtilisateur>%s</idUtilisateur></soap:%s>
                  </soapenv:Body>
                </soapenv:Envelope>""".formatted(operation, escape(userId), operation);
        try {
            String xml = client.post().uri(url)
                    .contentType(MediaType.TEXT_XML)
                    .body(envelope)
                    .retrieve()
                    .body(String.class);
            var factory = DocumentBuilderFactory.newInstance();
            factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
            return factory.newDocumentBuilder().parse(new InputSource(new StringReader(xml)));
        } catch (RestClientException e) {
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "Service SOAP indisponible");
        } catch (Exception e) {
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "Réponse SOAP illisible");
        }
    }

    private String text(Document doc, String tag) {
        var nodes = doc.getElementsByTagName(tag);
        if (nodes.getLength() == 0) {
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "Réponse SOAP incomplète : " + tag);
        }
        return nodes.item(0).getTextContent().trim();
    }

    private String escape(String s) {
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }
}