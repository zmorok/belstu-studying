use Realtor_DB;
go

-- 1
alter table Features
add node_path hierarchyid not null;
go

alter table Features
add [level] as node_path.GetLevel() persisted;
go

create unique index UX_Features_node_path
on Features(node_path);
go

create index IX_Features_level
on Features([level]);
go

insert into Features (name, node_path) values
(N'Удобства', hierarchyid::Parse('/1/')),

(N'Мебель', hierarchyid::Parse('/1/1/')),
(N'Спальная мебель', hierarchyid::Parse('/1/1/1/')),
(N'Кровать', hierarchyid::Parse('/1/1/1/1/')),
(N'Диван', hierarchyid::Parse('/1/1/1/2/')),
(N'Системы хранения', hierarchyid::Parse('/1/1/2/')),
(N'Шкаф', hierarchyid::Parse('/1/1/2/1/')),
(N'Комод', hierarchyid::Parse('/1/1/2/2/')),
(N'Обеденная мебель', hierarchyid::Parse('/1/1/3/')),
(N'Стол', hierarchyid::Parse('/1/1/3/1/')),
(N'Стулья', hierarchyid::Parse('/1/1/3/2/')),

(N'Электроника', hierarchyid::Parse ('/1/2/')),
(N'Кухонная техника', hierarchyid::Parse('/1/2/1/')),
(N'Холодильник', hierarchyid::Parse('/1/2/1/1/')),
(N'Микроволновая печь', hierarchyid::Parse('/1/2/1/2/')),
(N'Электрочайник', hierarchyid::Parse('/1/2/1/3/')),
(N'Бытовая техника', hierarchyid::Parse('/1/2/2/')),
(N'Стиральная машина', hierarchyid::Parse('/1/2/2/1/')),
(N'Утюг', hierarchyid::Parse('/1/2/2/2/')),
(N'Развлечения', hierarchyid::Parse('/1/2/3/')),
(N'Телевизор', hierarchyid::Parse('/1/2/3/1/')),

(N'Планировка', hierarchyid::Parse('/1/3/')),
(N'Дополнительные зоны', hierarchyid::Parse('/1/3/1/')),
(N'Балкон', hierarchyid::Parse('/1/3/1/1/')),
(N'Лоджия', hierarchyid::Parse('/1/3/1/2/')),
(N'Гардеробная', hierarchyid::Parse('/1/3/1/3/')),
(N'Санузел', hierarchyid::Parse('/1/3/2/')),
(N'Раздельный санузел', hierarchyid::Parse('/1/3/2/1/')),
(N'Совмещённый санузел', hierarchyid::Parse('/1/3/2/2/')),
(N'Доступность', hierarchyid::Parse('/1/3/3/')),
(N'Лифт', hierarchyid::Parse('/1/3/3/1/'));
go

-- 2
create or alter procedure GetSubFeatures @FeatureName nvarchar(120)
as
begin
    set nocount on;

    declare @ParentPath hierarchyid;

    select @ParentPath = node_path from Features where name = @FeatureName;

    if @ParentPath is null
    begin raiserror(N'Узел с таким именем не найден.', 16, 1); return; end

    select
        name,
        node_path.ToString() as node_path,
        [level]
    from Features
    where node_path.IsDescendantOf(@ParentPath) = 1 -- все потомки на любой глубине
    -- where node_path.GetAncestor(1) = @ParentPath -- те у кого родитель @ParentPath
      and node_path <> @ParentPath
    order by node_path;
end;
go

exec dbo.GetSubFeatures @FeatureName = N'Мебель';
exec dbo.GetSubFeatures @FeatureName = N'Электроника';
exec dbo.GetSubFeatures @FeatureName = N'Планировка';
go

select
    name,
    node_path.ToString() as node_path,
    [level]
    from Features
    where [level] = 2;
go

-- 3
create or alter procedure dbo.AddSubFeature
    @ParentName nvarchar(120),
    @ChildName nvarchar(120)
as
begin
    declare @ParentPath hierarchyid;
    declare @LastChild hierarchyid;
    declare @NewChildPath hierarchyid;

    select @ParentPath = node_path from Features where name = @ParentName;

    if @ParentPath is null
    begin print N'Родительский узел "' + @ParentName + N'" не найден'; return; end

    if exists (select 1 from Features where name = @ChildName)
    begin print N'Узел "' + @ChildName + N'" уже существует'; return; end

    select @LastChild = max(node_path) from Features
    where node_path.GetAncestor(1) = @ParentPath;

    set @NewChildPath = @ParentPath.GetDescendant(@LastChild, null);

    insert into Features(name, node_path) values(@ChildName, @NewChildPath);
end;
go

exec dbo.GetSubFeatures @FeatureName = N'Электроника';

exec dbo.AddSubFeature
    @ParentName = N'Развлечения',
    @ChildName = N'Ноутбук1';
go


-- 3
create or alter procedure dbo.MoveFeatureBranch
    @MoveNodeName nvarchar(120),
    @TargetNodeName nvarchar(120)
as
begin
    declare @OldRoot hierarchyid;
    declare @NewParent hierarchyid;
    declare @LastChild hierarchyid;
    declare @NewRoot hierarchyid;

    select @OldRoot = node_path from Features where name = @MoveNodeName;
    if @OldRoot is null
    begin print N'Узел "' + @MoveNodeName + N'" не найден'; return; end

    select @NewParent = node_path from Features where name = @TargetNodeName;
    if @NewParent is null
    begin print N'Узел "' + @TargetNodeName + N'" не найден'; return; end

    if @OldRoot = @NewParent
    begin print N'Нельзя переместить узел в самого себя'; return; end

    if @NewParent.IsDescendantOf(@OldRoot) = 1
    begin print N'Нельзя переместить ветку внутрь самой себя'; return; end

    -- последний потомок новой родительской ветки
    select @LastChild = max(node_path) from Features
    where node_path.GetAncestor(1) = @NewParent;

    -- построение нового пути для перемещаемой ветки (@NewRoot - новый путь)
    set @NewRoot = @NewParent.GetDescendant(@LastChild, null);

    -- перенос ветки (GetReparentedValue - построение нового пути для всех узлов)
    update Features
    set node_path = node_path.GetReparentedValue(@OldRoot, @NewRoot)
    where node_path.IsDescendantOf(@OldRoot) = 1;
end;
go

select
    name,
    node_path.ToString() as node_path,
    [level]
    from Features
    where [level] = 3;
go

exec dbo.GetSubFeatures @FeatureName = N'Мебель';
go

/*
Спальная мебель	    /1/1/1/	    3
Кровать	            /1/1/1/1/	4
Диван	            /1/1/1/2/	4
Системы хранения	/1/1/2/	    3
Шкаф	            /1/1/2/1/	4
Комод	            /1/1/2/2/	4
Обеденная мебель	/1/1/3/	    3
Стол	            /1/1/3/1/	4
Стулья	            /1/1/3/2/	4
*/

exec dbo.MoveFeatureBranch
    @MoveNodeName = N'Спальная мебель',
    @TargetNodeName = N'Электроника';
go

exec dbo.MoveFeatureBranch
    @MoveNodeName = N'Спальная мебель',
    @TargetNodeName = N'Мебель';
go