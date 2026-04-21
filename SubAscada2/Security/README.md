# Модуль аудита 

1. Для начала работы с модулем необходимо импортировать dplist [ActionsAudit_dpe.dpl](/dplisr/ActionsAudit_dpe.dpl) 
2. Для регистрации событий необходимо использовать static-функцию `ActionsAudit_registration::Registration` из [ActionsAudit_registration.ctl](/scripts/libs/classes/ActionsAudit/ActionsAudit_registration.ctl) 
3. Коды событий можно добавить в [ActionsAudit_events.ctl](/scripts/libs/ActionsAudit_events.ctl) и указать для каждого из кодов следующие параметры.

| Ключ параметра | Тип переменной | Описание |
|---|---|---|
| CategoryIS | ActionsAudit_category | Категория ИБ |
| ModuleName | Secur_Credentials | Имя модуля |
| Description | string | Описание события с ключами дополнительных параметров 'Текст события {{keyExample}}' |
| EventPriority | int | Приоритет события |

# Модуль входа

1. Необходимо в файле "config" внутри раздела [webClient] прописать "httpAuth=1" без кавычек.
2. Страница входа: https://localhost/data/ulc/start.html

