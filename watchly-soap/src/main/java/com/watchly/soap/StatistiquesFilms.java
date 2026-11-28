package com.watchly.soap;

import com.mongodb.client.MongoClient;
import com.mongodb.client.MongoClients;
import com.mongodb.client.MongoCollection;
import com.mongodb.client.model.Filters;
import jakarta.jws.WebMethod;
import jakarta.jws.WebParam;
import jakarta.jws.WebResult;
import jakarta.jws.WebService;
import org.bson.Document;

@WebService(serviceName = "StatistiquesFilmsService",
        portName = "StatistiquesFilmsPort",
        targetNamespace = "http://watchly.com/soap")
public class StatistiquesFilms {

    private final MongoClient client = MongoClients.create("mongodb://localhost:27017");
    private final MongoCollection<Document> films =
            client.getDatabase("watchly").getCollection("user_movies");

    @WebMethod
    @WebResult(name = "noteMoyenne")
    public double noteMoyenne(@WebParam(name = "idUtilisateur") String idUtilisateur) {
        double somme = 0;
        int nombre = 0;
        for (Document d : films.find(Filters.eq("userId", idUtilisateur))) {
            Integer note = d.getInteger("rating");
            if (note != null) {
                somme += note;
                nombre++;
            }
        }
        return nombre == 0 ? 0 : Math.round(somme / nombre * 100.0) / 100.0;
    }

    @WebMethod
    @WebResult(name = "repartition")
    public RepartitionStatut repartitionParStatut(@WebParam(name = "idUtilisateur") String idUtilisateur) {
        RepartitionStatut r = new RepartitionStatut();
        r.setAvoir(compter(idUtilisateur, "avoir"));
        r.setEncours(compter(idUtilisateur, "encours"));
        r.setVu(compter(idUtilisateur, "vu"));
        return r;
    }

    private int compter(String idUtilisateur, String statut) {
        return (int) films.countDocuments(Filters.and(
                Filters.eq("userId", idUtilisateur),
                Filters.eq("status", statut)));
    }
}