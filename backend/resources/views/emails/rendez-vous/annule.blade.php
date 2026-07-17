<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { background: #f44336; color: white; padding: 20px; text-align: center; border-radius: 5px 5px 0 0; }
        .content { background: #f9f9f9; padding: 20px; border: 1px solid #ddd; }
        .details { background: white; padding: 15px; border-radius: 5px; margin: 15px 0; }
        .footer { text-align: center; color: #777; font-size: 12px; margin-top: 20px; }
        .btn { display: inline-block; background: #4CAF50; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px; margin-top: 15px; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>❌ Rendez-vous Annulé</h1>
        </div>
        <div class="content">
            <p>Bonjour {{ $rendezVous->patient->user->prenom }} {{ $rendezVous->patient->user->nom }},</p>
            <p>Votre rendez-vous a été <strong>annulé</strong>. Voici les informations du rendez-vous concerné :</p>
            
            <div class="details">
                <p><strong>📅 Date :</strong> {{ \Carbon\Carbon::parse($rendezVous->date_reservation)->format('d/m/Y') }}</p>
                <p><strong>🕐 Heure :</strong> {{ $rendezVous->heure_debut }} - {{ $rendezVous->heure_fin }}</p>
                <p><strong>👨‍⚕️ Médecin :</strong> Dr {{ $rendezVous->medecin->user->prenom }} {{ $rendezVous->medecin->user->nom }}</p>
                <p><strong>🏥 Cabinet :</strong> {{ $rendezVous->medecin->cabinet }}</p>
                <p><strong>📋 Motif :</strong> {{ $rendezVous->motif ?? 'Non spécifié' }}</p>
            </div>
            
            <p>Vous pouvez prendre un nouveau rendez-vous en cliquant sur le lien ci-dessous :</p>
            <a href="#" class="btn">Prendre un nouveau rendez-vous</a>
            
            <p style="margin-top: 15px;">Si vous avez des questions, n'hésitez pas à contacter le secrétariat.</p>
        </div>
        <div class="footer">
            <p>MediGestion - Système de Gestion Hospitalière</p>
        </div>
    </div>
</body>
</html>