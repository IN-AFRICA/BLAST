from django.db import migrations, models


def vider(apps, schema_editor):
    apps.get_model("contacts", "Consentement").objects.filter(actuel=False).update(actuel=None)


def remplir(apps, schema_editor):
    apps.get_model("contacts", "Consentement").objects.filter(actuel=None).update(actuel=False)


class Migration(migrations.Migration):
    dependencies = [("contacts", "0001_initial")]

    operations = [
        migrations.RemoveConstraint("consentement", "un_consentement_actuel"),
        migrations.AlterField("consentement", "actuel", models.BooleanField(default=True, null=True)),
        migrations.RunPython(vider, remplir),
        migrations.AddConstraint(
            "consentement",
            models.UniqueConstraint(fields=("contact", "actuel"), name="un_consentement_actuel"),
        ),
    ]
