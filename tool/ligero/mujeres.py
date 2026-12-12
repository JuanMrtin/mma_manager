"""Las mujeres del circuito español, para que no entren en el juego, que es de
hombres. Sherdog no dice el sexo en la ficha, pero en los carteles las
mujeres solo pelean contra mujeres: cada grupo de peleadores unidos por sus
combates es de un solo sexo, y basta con mirar los nombres del grupo.

Uso:
    python tool/ligero/mujeres.py SALIDA.txt CARTELES.tsv...

Escribe una ficha de Sherdog por línea, y enseña cada grupo marcado para
revisarlo. Un nombre propio femenino suelto en un grupo de hombres (Andrea es
de hombre en Italia, Fabià en Cataluña) no lo cambia: hace falta que lo sea al
menos una cuarta parte del grupo.
"""
import csv
import sys
from collections import defaultdict

import base

FEMENINOS = set('''
maria laura ana sara sarah paula lucia marta cristina elena irene alba julia carla claudia raquel silvia
patricia beatriz noelia nerea ainhoa aitana alicia alejandra angela antonia carmen rocio nuria natalia
monica miriam mireia lorena lidia jessica judith ines isabel eva esther estefania sandra sonia susana tania
vanessa veronica victoria yolanda rebeca rosa pilar olga lara leire maite marina melissa naiara ariadna
arantxa berta blanca celia clara diana emma gemma jennifer joana karla karen katia kelly lisa lola luna
macarena martina mercedes nadia nancy nina noa olivia sofia sophie tamara valeria vera yasmina yasmin zoe
anais amanda adriana barbara camila catalina daniela fatima gabriela gloria ingrid iris jade jasmine jimena
leticia lucy magdalena manuela marisol maya mia naomi priscila rachel samanta selena sheila stephanie
tatiana teresa valentina viviana wendy ximena yaiza ane uxue irati amaia garazi ainara idoia miren hanna
hannah anna kateryna olena oksana svetlana irina ekaterina anastasia polina alina daria viktoria yulia
ksenia aleksandra agata joanna karolina weronika zuzana petra lucie chloe manon camille lea giulia chiara
francesca federica beatrice fabiola larissa juliana thais bruna livia bianca kaline mayra jenifer evelyn
nicole michelle ashley emily jessica megan rebecca charlotte amelia grace ruby holly abigail katie lauren
sabrina aurora alessia elisa giorgia noemi silvana luciana florencia agustina milagros rocio yanina romina
melina carolina marcela mariana paola lorena ivana tamires taila talita vitoria leidiane mirela izabela
amira salma yasmine meriem imane khadija zineb houda hajar nawal naima samira sanaa malika fatma ayse
elif zeynep merve aylin jana jelena milica ivana dragana tijana marija kristina katarina tereza veronika
dominika klaudia sylwia ewa monika magda gosia kinga roksana nathalie sandrine celine pauline elodie
justine marion lucile margaux oceane estelle gaelle amandine
elina dee yamila gissell gisela giselle karlay dounya geraldine isamar leonor mar annabruna nayara shamira
zejna cassandra luisa estrella dayana yaritza yesenia nicol jhoana johana yohana arianna ariana kiara
keila kenia lizbeth lisbeth mayte maite naomi noemi yamileth yuliana genesis dalia damaris ivonne iliana
ilenia ilaria debora deborah elisabet elizabeth esmeralda fabiana flavia graciela greta heidi helena
ilona inga jazmin jazmine josefina josephine katherine kathy lia lidia linda lourdes maribel marisa
maritza mayra melanie milena mirian naiara nerea paloma pamela perla raisa regina rosario salome sheyla
soledad tamara tania valery vanesa wanda xiomara yanet yaneth yanira yesica zaira zuriñe zurine
ayaka mizuki yuka rin saori miyu miyuu seika momoko sumire sakura nanami haruka mai mayu megumi emi yui
yuko kana kanako nao natsuki aya ayumi hikari kyoka misaki moe nana rena rika saki satomi shizuka yoko
yuri yuzuki kotone asuka akari airi ayane kokoro koyuru kazusa miki mina miku mio nanaka reina risa sae
sayaka tomoko tomomi yumi yuna yuina chie eri erika hana hanako harumi hiromi kaori kasumi keiko kumiko
mariko mayumi michiko nozomi sachiko shiori takako tamaki wakana yoshiko juri rumina sumika kanna
xiaonan weili jingnan yanan xiaoxue xiaoyu meiling
alena alexia alisa alana angelina arisa daniella desiree dinara fernanda giovanna gulmira gulsevar karine
kenza lili nicdali ornella raissa ranna rose rusalina samara sayury silvania takhmina zumrud norika zemfira
aigerim madina aruzhan kamila amina zarina gulnara saule akmaral asel aliya aizhan zhanna nazerke mariya
anzhelika yekaterina evgeniya kseniya olesya lyudmila galina nadezhda tatyana larisa viktoriya liliya
milana elvira alsu guzel leysan qiong
'''.split())


def main():
    salida, carteles = sys.argv[1], sys.argv[2:]
    rivales = defaultdict(set)
    nombre = {}
    for ruta in carteles:
        for r in csv.DictReader(open(ruta, encoding='utf-8'), delimiter='\t'):
            a, b = r['a_url'], r['b_url']
            if a and b:
                rivales[a].add(b)
                rivales[b].add(a)
                nombre[a], nombre[b] = r['a_nombre'], r['b_nombre']
    grupo = {}
    grupos = []
    for inicio in rivales:
        if inicio in grupo:
            continue
        g, pila = [], [inicio]
        grupo[inicio] = len(grupos)
        while pila:
            u = pila.pop()
            g.append(u)
            for v in rivales[u]:
                if v not in grupo:
                    grupo[v] = len(grupos)
                    pila.append(v)
        grupos.append(g)

    def femenino(u):
        n = base.normal(nombre[u]).split()
        return bool(n) and n[0] in FEMENINOS

    mujeres = []
    for g in grupos:
        f = sum(femenino(u) for u in g)
        if f and f >= len(g) / 4:
            mujeres += g
            print(f'grupo de {len(g)}, {f} con nombre de mujer:', ', '.join(sorted(nombre[u] for u in g))[:300])
    print(len(grupos), 'grupos;', len(mujeres), 'mujeres')
    open(salida, 'w', encoding='utf-8').write('\n'.join(sorted(mujeres)) + '\n')


if __name__ == '__main__':
    main()
