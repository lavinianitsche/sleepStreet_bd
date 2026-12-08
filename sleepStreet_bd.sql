create database if not exists sleepstreet;
use sleepstreet;

set foreign_key_checks = 0;

-- 1. Tabela Usuário (Ajustada com os nomes exatos do DER: eh_maior_idade e tipo_perfil)
create table usuario (
    id_usuario int auto_increment primary key,
    nome varchar(100) not null,
    email varchar(100) not null unique,
    senha_hash varchar(255) not null,
    data_nascimento date not null,
    eh_maior_idade boolean not null default false, 
    id_responsavel_legal int null, 
    tipo_perfil enum('viajante_solo', 'viajante_dependente', 'administrador') not null default 'viajante_solo',
    consentimento_lgpd_geo boolean not null default false, 
    data_cadastro timestamp not null default current_timestamp,
    
    constraint fk_usuario_responsavel foreign key (id_responsavel_legal) 
        references usuario(id_usuario) on delete set null
) engine=innodb;

create table viagem (
    id_viagem int auto_increment primary key,
    id_viajante int not null,
    titulo_viagem varchar(120) not null,
    tipo_viagem enum('lazer', 'negocios') not null,
    destino_cidade varchar(100) not null,
    destino_pais varchar(100) not null,
    fuso_horario_destino varchar(50) not null,
    data_inicio date not null,
    data_fim date not null,
    orcamento_total decimal(12,2) not null check (orcamento_total >= 0),
    ativa boolean not null default true,
    data_criacao timestamp not null default current_timestamp,
    
    constraint fk_viagem_viajante foreign key (id_viajante) 
        references usuario(id_usuario) on delete cascade
) engine=innodb;

create table estabelecimento (
    id_estabelecimento int auto_increment primary key,
    nome varchar(150) not null,
    categoria enum('restaurante', 'mercado', 'hotel', 'atracao', 'outros') not null,
    faixa_preco enum('economico', 'moderado', 'luxo') not null,
    avaliacao_media decimal(3,2) default 0.00, 
    latitude decimal(10,8) not null,
    longitude decimal(11,8) not null,
    horario_abertura time null,
    horario_fechamento time null,
    ativo boolean not null default true
) engine=innodb;

create table estabelecimento_favorito (
    id_favorito int auto_increment primary key,
    id_usuario int not null,
    id_estabelecimento int not null,
    data_adicao timestamp not null default current_timestamp,
    
    constraint fk_favorito_usuario foreign key (id_usuario) 
        references usuario(id_usuario) on delete cascade,
    constraint fk_favorito_estabelecimento foreign key (id_estabelecimento) 
        references estabelecimento(id_estabelecimento) on delete cascade,
    constraint uq_usuario_estabelecimento_favorito unique (id_usuario, id_estabelecimento)
) engine=innodb;

create table avaliacao_estabelecimento (
    id_avaliacao int auto_increment primary key,
    id_estabelecimento int not null,
    id_usuario int not null,
    id_viagem int not null, 
    nota int not null check (nota >= 1 and nota <= 5),
    comentario text null,
    data_avaliacao timestamp not null default current_timestamp,
    
    constraint fk_avaliacao_estabelecimento foreign key (id_estabelecimento) 
        references estabelecimento(id_estabelecimento) on delete cascade,
    constraint fk_avaliacao_usuario foreign key (id_usuario) 
        references usuario(id_usuario) on delete cascade,
    constraint fk_avaliacao_viagem foreign key (id_viagem) 
        references viagem(id_viagem) on delete cascade,
    constraint uq_avaliacao_usuario_estabelecimento_viagem unique (id_usuario, id_estabelecimento, id_viagem)
) engine=innodb;

create table despesa_viagem (
    id_despesa int auto_increment primary key,
    id_viagem int not null,
    categoria enum('transporte', 'hospedagem', 'alimentacao', 'passeios', 'outros') not null,
    descricao varchar(150) not null,
    valor_despesa decimal(10,2) not null check (valor_despesa > 0),
    data_despesa timestamp not null,
    
    constraint fk_despesa_viagem foreign key (id_viagem) 
        references viagem(id_viagem) on delete cascade
) engine=innodb;

create table item_bagagem_catalogo (
    id_item_catalogo int auto_increment primary key,
    nome_item varchar(100) not null,
    perfil_viagem enum('lazer', 'negocios') not null, 
    clima_indicado varchar(30) null 
) engine=innodb;

create table checklist_bagagem (
    id_checklist_item int auto_increment primary key,
    id_viagem int not null,
    nome_item varchar(100) not null,
    item_checado boolean not null default false,
    incluso_manualmente boolean not null default false, 
    
    constraint fk_checklist_viagem foreign key (id_viagem) 
        references viagem(id_viagem) on delete cascade
) engine=innodb;

-- 2. Tabela Reembolso (Ajustada com os nomes exatos do DER: descricao_incidente e valor_total_pleiteado)
create table solicitacao_reembolso (
    id_reembolso int auto_increment primary key,
    id_viagem int not null,
    id_solicitante int not null,
    descricao_incidente text not null,
    valor_total_pleiteado decimal(10,2) not null check (valor_total_pleiteado > 0),
    url_comprovante_anexo varchar(255) not null, 
    status enum('pendente', 'em_analise', 'aprovado', 'rejeitado', 'pago') not null default 'pendente',
    id_moderador_analista int null, 
    data_solicitacao timestamp not null default current_timestamp,
    data_atualizacao timestamp not null default current_timestamp on update current_timestamp,
    
    constraint fk_reembolso_viagem foreign key (id_viagem) 
        references viagem(id_viagem) on delete cascade,
    constraint fk_reembolso_solicitante foreign key (id_solicitante) 
        references usuario(id_usuario) on delete cascade,
    constraint fk_reembolso_moderador foreign key (id_moderador_analista) 
        references usuario(id_usuario) on delete set null
) engine=innodb;

create table historico_status_reembolso (
    id_historico int auto_increment primary key,
    id_reembolso int not null,
    status_anterior enum('pendente', 'em_analise', 'aprovado', 'rejeitado', 'pago') null,
    status_novo enum('pendente', 'em_analise', 'aprovado', 'rejeitado', 'pago') not null,
    observacao_moderador text null,
    id_modificador int not null, 
    data_modificacao timestamp not null default current_timestamp,
    
    constraint fk_historico_reembolso foreign key (id_reembolso) 
        references solicitacao_reembolso(id_reembolso) on delete cascade,
    constraint fk_historico_modificador foreign key (id_modificador) 
        references usuario(id_usuario) on delete cascade
) engine=innodb;

set foreign_key_checks = 1;

-- Índices mantidos
create index idx_estabelecimento_geo on estabelecimento (latitude, longitude);
create index idx_estabelecimento_cat_preco on estabelecimento (categoria, faixa_preco);
create index idx_despesa_viagem on despesa_viagem (id_viagem);
create index idx_viagem_usuario on viagem (id_viajante);