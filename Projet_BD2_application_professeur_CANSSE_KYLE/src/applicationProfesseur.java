import java.sql.*;
import java.util.Locale;
import java.util.Scanner;

public class applicationProfesseur {


    public static void main(String[] args){
        Scanner scanner = new Scanner(System.in);
        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            System.out.println("Driver PostgreSQL manquant !");
            System.exit(1);
        }
        String url="jdbc:postgresql://172.24.2.6:5432/dbkylecansse"; //version machine école
        Connection conn=null;
        try {
            conn= DriverManager.getConnection(url,"kylecansse","QD372RLHB");
            System.out.println("connection established......");
        } catch (SQLException e) {
            System.out.println("Impossible de joindre le server !");
            System.exit(1);
        }

        /*String url="jdbc:postgresql://localhost:5432/postgres"; //version machine perso
        Connection conn=null;
        try {
            conn= DriverManager.getConnection(url,"postgres","Free$tyle2702");
            System.out.println("connection established......");
        } catch (SQLException e) {
            System.out.println("Impossible de joindre le server !");
            System.exit(1);
        }*/
        int choix=1;

        do {
            System.out.println();
            System.out.println("1-Encoder un étudiant");
            System.out.println("2-Encoder une entreprise");
            System.out.println("3-Encoder nouveau mot-clé");
            System.out.println("4-Afficher offres de stages non-validées");
            System.out.println("5-Valider une offre de stage non-validée");
            System.out.println("6-Afficher offres de stages validées");
            System.out.println("7-Afficher les étudiants n'ayant pas de stage");
            System.out.println("8-Afficher les offres de stages attribuées");

            choix = scanner.nextInt();
            switch (choix) {
                case 1: ajouterEtudiant(conn);
                    break;
                case 2: ajouterEntreprise(conn);
                    break;
                case 3: ajouterMotCle(conn);
                    break;
                case 4: nonValide(conn);
                    break;
                case 5: valider(conn);
                    break;
                case 6: valide(conn);
                    break;
                case 7: candidaturesNAcceptee(conn);
                    break;
                case 8: offresAttribuees(conn);
                    break;
            }
        }while (choix != 0);




    }

    private static void ajouterEtudiant(Connection con){ //ajoute yun étudiant à la DB
        String sel= BCrypt.gensalt();
        Scanner scn = new Scanner(System.in);

        String nom,prenom,adresse_mail,semestre,mdp;
        System.out.println();
        System.out.println("entrez le prenom de l'etudiant : ");
        prenom = scn.nextLine();
        System.out.println("entrez le nom de l'etudiant : ");
        nom = scn.nextLine();
        System.out.println("entrez l'adresse_mail de l'etudiant : ");
        adresse_mail = scn.nextLine();
        System.out.println("entrez le semestre de l'etudiant : ");
        semestre = scn.nextLine();
        System.out.println("entrez le mot de passe de l'etudiant : ");
        mdp = scn.nextLine();
        mdp = BCrypt.hashpw(mdp,sel);


        try {

            PreparedStatement ps = con.prepareStatement("SELECT ecole.insererEtudiant(?,?,?,?,?);");
            ps.setString(1, nom);
            ps.setString(2, prenom);
            ps.setString(3, adresse_mail);
            ps.setString(4, semestre);
            ps.setString(5, mdp);
            ps.execute();
        } catch (SQLException se) {
            System.out.println("Erreur lors de l’ajout de l'étudiant");

        }
    }

    private static void ajouterEntreprise(Connection connection){ // ajoute une entreprise à la DB
        String sel= BCrypt.gensalt();
        Scanner scn = new Scanner(System.in);

        String identifiant, nom, adresse, adresse_mail, mdp;

        System.out.println();
        System.out.println("Entrez le nom de l'entreprise");
        nom = scn.nextLine();
        System.out.println("Entrez l'identifiant de l'entreprise (3 lettres basé sur le nom de l'entreprise) : ");
        identifiant = scn.nextLine();
        identifiant = identifiant.toUpperCase(Locale.ROOT);
        System.out.println("Entrez l'adresse de l'entreprise");
        adresse = scn.nextLine();
        System.out.println("Entrez l'adresse e_mail de l'entreprise");
        adresse_mail = scn.nextLine();
        System.out.println("Entrez le mot de passe de l'entreprise");
        mdp = scn.nextLine();
        mdp = BCrypt.hashpw(mdp,sel);


        try {

            PreparedStatement ps = connection.prepareStatement("SELECT ecole.insererEntreprise(?,?,?,?,?);");
            ps.setString(1, identifiant);
            ps.setString(2, nom);
            ps.setString(3, adresse);
            ps.setString(4, adresse_mail);
            ps.setString(5, mdp);
            ps.execute();
        } catch (SQLException se) {
            System.out.println("Erreur lors de l’ajout de l'entreprise...");

        }

    }
    private static void ajouterMotCle(Connection c){ // Ajoute un mot-cmé à la DB
        Scanner scn = new Scanner(System.in);
        String mot;

        System.out.println();
        System.out.println("Entrez le mot que vous souhaitez encoder");
        mot = scn.nextLine();

        try {

            PreparedStatement ps = c.prepareStatement("INSERT INTO ecole.mots_cles values (DEFAULT,?)");
            ps.setString(1, mot);
            ps.execute();

        } catch (SQLException se) {
            System.out.println("Impossible d'ajouter le mot-clé entré");

        }
    }

    private static void nonValide(Connection connect){ // Affiche les offres de stages non validées
        try {
            PreparedStatement ps = connect.prepareStatement("SELECT of.code, of.semestre, entr.nom, of.description FROM ecole.offres_stages of, ecole.entreprises entr WHERE of.etat = 'non validée' AND of.entreprise = entr.id_entreprise");
            try(ResultSet rs= ps.executeQuery()){
                DBTablePrinter.printResultSet(rs);
            }
        } catch (SQLException se) {
            System.out.println("erreur...");

        }
    }

    private static void valider(Connection con){ // permet de valider une offre de stage
        Scanner scn = new Scanner(System.in);

        String code;
        System.out.println();
        System.out.println("Entrez le code du stage que vous souhaitez valider");
        code = scn.nextLine();

        try {

            PreparedStatement ps = con.prepareStatement("SELECT ecole.valider(?);");
            ps.setString(1, code);
            ps.execute();
        } catch (SQLException se) {
            System.out.println("Validation impossible... l'offre que vous tentez de valider est peu-être déja validée ou attribuée");

        }
    }

    private static void valide(Connection connect){ // Affiche les offres de stage Validées
        try {
            PreparedStatement ps = connect.prepareStatement("SELECT of.code, of.semestre, entr.nom, of.description FROM ecole.offres_stages of, ecole.entreprises entr WHERE of.etat = 'validée' AND of.entreprise = entr.id_entreprise");
            try(ResultSet rs= ps.executeQuery()){
                DBTablePrinter.printResultSet(rs);
            }
        } catch (SQLException se) {
            System.out.println("erreur...");

        }
    }


    private static void candidaturesNAcceptee(Connection connect){ // Affiche les étudiants n'ayant aucune offre de stage acceptées
        try {
            PreparedStatement ps = connect.prepareStatement("SELECT et.nom, et.prenom, et.adresse_mail, et.semestre, et.nb_candidatures" +
                                                                " FROM ecole.etudiants et " +
                                                                "WHERE et.id_etudiant NOT IN (SELECT ca.etudiant FROM ecole.candidatures ca WHERE ca.etat = 'acceptée')");
            try(ResultSet rs= ps.executeQuery()){
                DBTablePrinter.printResultSet(rs);
            }
        } catch (SQLException se) {
            System.out.println("erreur...");

        }
    }

    private static void offresAttribuees(Connection connect){ // Affiche les offres de stages ayant été attribuées.
        try {
            PreparedStatement ps = connect.prepareStatement("SELECT of.code, en.nom, et.nom, et.prenom\n" +
                                                                "FROM ecole.etudiants et, ecole.offres_stages of, ecole.entreprises en, ecole.candidatures ca\n" +
                                                                "WHERE of.entreprise = en.id_entreprise\n" +
                                                                "AND of.id_offre = ca.offre_stage\n" +
                                                                "AND ca.etudiant = et.id_etudiant\n" +
                                                                "AND of.etat = 'attribuée'\n" +
                                                                "AND ca.etat = 'acceptée'");
            try(ResultSet rs= ps.executeQuery()){
                DBTablePrinter.printResultSet(rs);
            }
        } catch (SQLException se) {
            System.out.println("erreur...");

        }
    }




}