-- 龙语秘典协议
local DLSCodeCmd = class('DLSCodeCmd')

function DLSCodeCmd:ctor()
    self.control = DLSCodeController:getInstance()
end
-- 
function DLSCodeCmd:reqBookData()
    local params = nil
    utils.requestServer('dragon_spell.data', params, nil, function ( tbl )
        local model = self.control:getModel()
        model:parse(tbl)
        CCSafeNotificationCenter:postNotification("MSG_GET_BOOK_DATA")
	end )
end

function DLSCodeCmd:reqBook()
   
    utils.requestServer('dragon_spell.data', nil, nil, function ( tbl )
        local model = self.control:getModel()
        model:parse(tbl)
        self.control:setIsGetData()
        CCSafeNotificationCenter:postNotification("MSG_GET_BOOK_DATA",tbl)
	end )
end

-- 创建龙语书
function DLSCodeCmd:reqCreateBook(name)
    local params = {{"name",CCString:create(name)}}
    utils.requestServer('dragon_spell.create', params, nil, function ( tbl )
        local model = self.control:getModel()
        model:addBook(tbl)
        gNotifierCenter:trigger("MSG_CREATE_BOOK",tbl)
	end )
end
-- 修改龙语书名字
function DLSCodeCmd:reqChangeName(id,name)
    local params = {{"uuid",CCString:create(id)},{"name",CCString:create(name)}}
    utils.requestServer('dragon_spell.modify_name', params, nil, function ( tbl )
        local model = self.control:getModel()
        model:upBook(tbl)
        --self.control:getNoticeCenter():trigger(NightCityEvents.NightPetOnList, tbl)
        CCSafeNotificationCenter:postNotification("MSG_GET_BOOK_DATA")
	end )
end
-- 章节数据
function DLSCodeCmd:reqBookInfo(id)
    local params = {{"uuid",CCString:create(id)}}
    utils.requestServer('dragon_spell.book_info', params, nil, function ( tbl )
        local model = self.control:getModel()
        --model:parse(tbl)
        gNotifierCenter:trigger("MSG_GET_PAGE_DATA",tbl)
	end )
end
-- 章节解锁
function DLSCodeCmd:reqPageUnLock(id,pageId)
    local params = {{"uuid",CCString:create(id)},{"pageId",CCString:create(pageId)}}
    utils.requestServer('dragon_spell.unlock_page', params, nil, function ( tbl )
        local model = self.control:getModel()
        --model:parse(tbl)
        if id == "" then
            model:addBook(tbl)
        else
            model:upBook(tbl)
        end
        gNotifierCenter:trigger("MSG_UNLOCK_PAGE",tbl)
	end )
end
-- 升级
function DLSCodeCmd:upLevel(bookId,pageId,worldId,itemStr)
    local params =  {{"bookUuid",CCString:create(bookId)},{"pageUuid",CCString:create(pageId)},{"wordsId",CCString:create(worldId)},{"itemStr",CCString:create(itemStr)}}
    utils.requestServer('dragon_spell.add_exp', params, nil, function ( tbl )
        self.control:refreshBook(tbl)
        if not table.isNilOrEmpty(tbl.rewardArr) then
            local rewardArr = {}
            for index, v in ipairs(tbl.rewardArr) do
                local reward = {
                    value = {
                        itemId = v.value.itemId,
                        count = v.value.count,
                        rewardAdd = v.value.rewardAdd
                    },
                    type = v.type
                }
                table.insert(rewardArr,reward)
            end
            createTableFlyReward(rewardArr,false)
        end
        gNotifierCenter:trigger("MSG_ADD_EXP_BACK",tbl)
	end )
end
-- 穿戴
function DLSCodeCmd:bookEquip(id,dragonUuid)
    local params = {{"bookUuid",CCString:create(id)},{"dragonUuid",CCString:create(dragonUuid)}}
    utils.requestServer('dragon_spell.put_on', params, nil, function ( tbl )
        local model = self.control:getModel()
        local data = nil
        for key, v in pairs(tbl.bookArr) do
            model:upBook(v)
            if v.uuid == tbl.infoDic.bookUuid then
                data = v
            end
        end
        gNotifierCenter:trigger("MSG_EQUIP_MOVE_CODE",data)
	end )
end
-- 卸载
function DLSCodeCmd:bookRemove(id,dragonUuid)
    local params = {{"bookUuid",CCString:create(id)}}
    utils.requestServer('dragon_spell.take_off', params, nil, function ( tbl )
        local model = self.control:getModel()
        model:upBook(tbl)
        gNotifierCenter:trigger("MSG_EQUIP_MOVE_CODE",tbl)
	end )
end

return DLSCodeCmd