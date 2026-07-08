local OneKeyBuffManager = require("game.OneKeyBuff.OneKeyBuffManager")
local OneKeyBuffSelectDetailCell = class("OneKeyBuffSelectDetailCell", function()
    return cc.Layer:create()
end)

function OneKeyBuffSelectDetailCell:create(idx)
    local ret = OneKeyBuffSelectDetailCell.new()
    Drequire("game.OneKeyBuff.OneKeyBuffSelectDetailCell_ui"):create(ret)
    
    return ret
end

function OneKeyBuffSelectDetailCell:refreshCell(info , idx)
    if nil == info then 
        return
    end
--      from: OneKeyBuffSelectDetailCell.lua:50: in function 'refreshCell'
-- [19:19:18.530][158b2380][CRI](LUA) $$$ - "OneKeyBuffSelectDetailCell:refreshCell 1" = {
-- [19:19:18.530][158b2380][CRI](LUA) $$$ -     "alliance_order" = "19"
-- [19:19:18.530][158b2380][CRI](LUA) $$$ -     "buffColor"      = "3"
-- [19:19:18.530][158b2380][CRI](LUA) $$$ -     "buffId"         = "108802"
-- [19:19:18.530][158b2380][CRI](LUA) $$$ -     "buffName"       = "101402"
-- [19:19:18.531][158b2380][CRI](LUA) $$$ -     "cd_time"        = "1"
-- [19:19:18.531][158b2380][CRI](LUA) $$$ -     "city_buff"      = "1"
-- [19:19:18.531][158b2380][CRI](LUA) $$$ -     "color"          = "3"
-- [19:19:18.531][158b2380][CRI](LUA) $$$ -     "description"    = "9200408|9200325|9200389|9200434"
-- [19:19:18.531][158b2380][CRI](LUA) $$$ -     "endTime"        = 0
-- [19:19:18.550][158b2380][CRI](LUA) $$$ -     "icon"           = "item502"
-- [19:19:18.550][158b2380][CRI](LUA) $$$ -     "id"             = "200416"
-- [19:19:18.550][158b2380][CRI](LUA) $$$ -     "is_gift"        = "0"
-- [19:19:18.550][158b2380][CRI](LUA) $$$ -     "lv"             = "5"
-- [19:19:18.550][158b2380][CRI](LUA) $$$ -     "lv_limit"       = "1"
-- [19:19:18.551][158b2380][CRI](LUA) $$$ -     "main_num"       = "30"
-- [19:19:18.551][158b2380][CRI](LUA) $$$ -     "name"           = "9200407|9200325|9200347"
-- [19:19:18.551][158b2380][CRI](LUA) $$$ -     "order_num"      = "30000040"
-- [19:19:18.551][158b2380][CRI](LUA) $$$ -     "page"           = "1"
-- [19:19:18.551][158b2380][CRI](LUA) $$$ -     "pages"          = "2"
-- [19:19:18.551][158b2380][CRI](LUA) $$$ -     "price"          = "250"
-- [19:19:18.552][158b2380][CRI](LUA) $$$ -     "price_all"      = "50000"
-- [19:19:18.552][158b2380][CRI](LUA) $$$ -     "price_hot"      = "250"
-- [19:19:18.552][158b2380][CRI](LUA) $$$ -     "startTime"      = 0
-- [19:19:18.552][158b2380][CRI](LUA) $$$ -     "store_order"    = "208"
-- [19:19:18.552][158b2380][CRI](LUA) $$$ -     "type"           = "4"
-- [19:19:18.552][158b2380][CRI](LUA) $$$ -     "type2"          = "3"
-- [19:19:18.552][158b2380][CRI](LUA) $$$ -     "use"            = "1"
-- [19:19:18.553][158b2380][CRI](LUA) $$$ - }
-- [19:19:18.553][158b2380][INF](DEF) Max int: 214

    self.ui.m_limitNodeL:setVisible(true)
    self.ui.spr_open:setVisible(false)
    self.ui.m_buyBtnNodeL:setVisible(true)
    self.m_info = info
    -- dump(self.m_info, "OneKeyBuffSelectDetailCell:refreshCell " .. idx)
    if self.m_info and self.m_info.icon then
        local img = CCLoadSprite:call("createSprite", self.m_info.icon .. ".png")
        self.ui.m_picNode1:addChild(img)
    end
    -- self.ui.m_nameLabel1:setString(getLang(self.m_info.buffName))
    local bgPicName = CCCommonUtilsForLua:call("getToolBgByColor", tonumber(self.m_info.color))
    self.ui.m_picBG1:setSpriteFrame(CCLoadSprite:call("loadResource", bgPicName))

    local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_info.id))
    if tinfo == nil then
        return
    end

    local count = tinfo:call("getCNT")
    self.ui.m_limitL_count3:setString(count)

    self.ui.m_nameLabel1:setString(getLang(self.m_info.name))
    self.ui.m_nameLabel2:setString(getLang(self.m_info.description))

    local selectedTyp = self.m_info.type2
    self.m_selectTbl = {}
    
    local allTbl = OneKeyBuffManager.tempSelectTbl
    if allTbl and allTbl.statusList then
        for k,v in pairs(allTbl.statusList) do
            if v.statusType and tonumber(v.statusType) == tonumber(selectedTyp) then
                self.m_selectTbl = v
                break
            end
        end
    end

    dump(self.m_selectTbl, "self.m_selectTblself.m_selectTbl")
    if self.m_selectTbl and self.m_selectTbl.itemId and tonumber(self.m_info.id) == tonumber(self.m_selectTbl.itemId) then
        self.ui.btn_select:setVisible(false)
        self.ui.btn_unSelect:setVisible(true)
        self.ui.m_priceLabel1:setString(getLang("108532")) -- 108532=取消
    else
        self.ui.btn_select:setVisible(true)
        self.ui.btn_unSelect:setVisible(false)
        self.ui.m_priceLabel1:setString(getLang("101731")) -- 101731 = 选择
    end
end

function OneKeyBuffSelectDetailCell:onUnSelectClick(  )
    self.ui.btn_select:setVisible(true)
    self.ui.btn_unSelect:setVisible(false)
    self.ui.m_priceLabel1:setString(getLang("101731"))
    --重置选择
    OneKeyBuffManager.tempSelectTbl.statusList[self.m_info.type2] = nil
    -- table.remove(OneKeyBuffManager.tempSelectTbl.statusList, self.m_info.type2)
    dump(OneKeyBuffManager.tempSelectTbl, " unselect OneKeyBuffManager.tempSelectTbl")
end

function OneKeyBuffSelectDetailCell:onSelectClick(  )
    self.ui.btn_select:setVisible(false)
    self.ui.btn_unSelect:setVisible(true)
    self.ui.m_priceLabel1:setString(getLang("108532"))
    --重置选择
    local tempTbl = {}
    tempTbl.itemId = self.m_info.id
    tempTbl.icon = self.m_info.icon
    tempTbl.startTime = self.m_info.startTime
    tempTbl.endTime = self.m_info.endTime
    tempTbl.color = self.m_info.color
    tempTbl.statusType = self.m_info.type2

    OneKeyBuffManager.tempSelectTbl.statusList[self.m_info.type2] = tempTbl
    dump(OneKeyBuffManager.tempSelectTbl, "OneKeyBuffManager.tempSelectTbl")
    --发送消息
    local dict = CCDictionary:create() 
    dict:setObject(CCString:create(self.m_info.id), "itemId")
    CCSafeNotificationCenter:postNotification("OneKeyBuffSelectDetailCell_selected", dict)
end

function OneKeyBuffSelectDetailCell:refreshSelected( dict )
    local tbl = dictToLuaTable(dict)
    dump(tbl, "OneKeyBuffSelectDetailCell:refreshSelected")
    if tonumber(tbl.itemId) ~= tonumber(self.m_info.id) then
        self.ui.btn_select:setVisible(true)
        self.ui.btn_unSelect:setVisible(false)
        self.ui.m_priceLabel1:setString(getLang("101731"))
    end
end

function OneKeyBuffSelectDetailCell:onEnter()
    Dprint("OneKeyBuffSelectDetailCell:onEnter")
    registerScriptObserver(self, self.refreshSelected, "OneKeyBuffSelectDetailCell_selected")
end

function OneKeyBuffSelectDetailCell:onExit()
    Dprint("OneKeyBuffSelectDetailCell:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "OneKeyBuffSelectDetailCell_selected")
end

return OneKeyBuffSelectDetailCell