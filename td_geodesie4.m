% Tancrède PAIN - Salomé TOLILA - TD Géodésie 4

% Import des données transformées (Circée)
donnees=load("donnes_transfo_circee.txt");
[l,c]=size(donnees);

%Coordonnées du marégraphe :
Long_M= 8.762987 ; % deg
Lat_M = 41.922642 ; % deg
Rt_moy= 6369 ; % km

% Distance orthodromique
Sortho=zeros(l,1); % km
for i=1:l
    cos_psi = sind(Lat_M) * sind(donnees(i,2)) + cosd(Lat_M) * cosd(donnees(i,2)) * cosd( Long_M - donnees(i,3));
    Sortho(i)= Rt_moy*acos(cos_psi); %km
end


Sortho_deb=Sortho(1);
Sortho_fin=Sortho(end);
Sortho_max=max(Sortho);
Sortho_moy=mean(Sortho);


%% vitesse moyenne du catamaran

dist_initiale=0;
V=[];
for i = 1:l

    if (Sortho(i) > 1) & (dist_initiale==0)
        dist_initiale=Sortho(i);
    elseif Sortho(i) < 1
        dist_initiale=0;
    else
        vitesse= (abs(Sortho(i)-Sortho(i-1))*1000)/ ((donnees(i,1)-donnees(i-1,1))*(24*60*60)); % m/s - valeur absolue
        V=[V ; vitesse];
    end
end

% écart-type
[Sigma,moy_V]=std(V);


%% pente en mer
figure()
scatter(Sortho,donnees(:,4),'.')
xlabel("distance orthodromique (km)")
ylabel("hauteur (m) ")
hold on

p=polyfit(Sortho, donnees(:,4),1);
f = polyval(p,Sortho);
plot(Sortho,f,'-r')


%% regression linéaire en scindant les donnees
% séparation des données
H_pour_d_inf18km=[];
d_inf18km=[];
H_pour_d_sup18km=[];
d_sup18km=[];

for i=1:l
    if Sortho(i) < 18
        H_pour_d_inf18km=[H_pour_d_inf18km; donnees(i,4)];
        d_inf18km=[d_inf18km; Sortho(i)];
    else
        H_pour_d_sup18km=[H_pour_d_sup18km; donnees(i,4)];
        d_sup18km=[d_sup18km; Sortho(i)];
    end
end

% pente en mer
figure()
scatter(Sortho,donnees(:,4),'.',DisplayName="Hauteur mesurée en fonction de la distance")
xlabel("distance orthodromique (km)")
ylabel("hauteur (m) ")
hold on

p1=polyfit(d_inf18km, H_pour_d_inf18km,1);
nom1="a = " + num2str(p1(1)*100) + " cm/km , b = "+ num2str(p1(2)) + " km";
f1 = polyval(p1,d_inf18km);
plot(d_inf18km,f1,'-r',DisplayName=nom1 )
hold on
p2=polyfit(d_sup18km, H_pour_d_sup18km,1);
nom2="a = " + num2str(p2(1)*100) + " cm/km , b = "+ num2str(p2(2))+ " km";
f2 = polyval(p2,d_sup18km);
plot(d_sup18km,f2,'-m',DisplayName=nom2)
legend 


%% Carte des hauteurs en mer sur les données observées
figure()
scatter(donnees(:,2),donnees(:,3),36, donnees(:,4),'filled')
colormap('jet')
c=colorbar;
xlabel("Longitude (°)")
ylabel("Latitude (°)")
title(c,"Hauteur (m)")
xlim=([41.7, 42]);
ylim=([8.5 , 8.8]);

%% Carte générale des hauteurs en mer

% Calcul des points appartenant au rectangle englobant:

pt_depart=donnees(1,2:3);
pt_min=[min(donnees(:,2)) min(donnees(:,3))];

Long_rect=[];
Lat_rect=[];

pt_rectangle=[];

for i= pt_min(1):0.005:pt_depart(1)
    Long_rect=[Long_rect; i];
    for j= pt_min(2):0.005:pt_depart(2)
        Lat_rect=[Lat_rect; j];
   
        pt_rectangle=[pt_rectangle; i j];
    end
end

[l_rect, ~]= size(pt_rectangle);

% Distance orthodromique entre les points du rectangle et le marégraphe
Sortho_rect=zeros(l_rect,1); % km
for i=1:l_rect
    cos_psi = sind(Lat_M) * sind(pt_rectangle(i,1)) + cosd(Lat_M) * cosd(pt_rectangle(i,1)) * cosd( Long_M - pt_rectangle(i,2));
    Sortho_rect(i)= Rt_moy*acos(cos_psi); %km
end

% Hauteur en mer associée:

Hauteur_rect=zeros(l_rect,1);
for i=1:l_rect
    if Sortho_rect(i) < 18
        Hauteur_rect(i)= Sortho_rect(i)*p1(1)+p1(2);
    else
        Hauteur_rect(i)= Sortho_rect(i)*p2(1)+p2(2);
    end
end

%% Carte des hauteurs en mer sur les données simulées
figure()
scatter(pt_rectangle(:,1),pt_rectangle(:,2),36, Hauteur_rect,'filled')
colormap('jet')
c=colorbar;
xlabel("Longitude (°)")
ylabel("Latitude (°)")
title(c,"Hauteur (m)")
xlim=([41.7, 42]);
ylim=([8.5 , 8.8]);


TABLEAU=[ donnees Sortho];
MATLAB_to_TEXT(TABLEAU, "points_finaux.txt")