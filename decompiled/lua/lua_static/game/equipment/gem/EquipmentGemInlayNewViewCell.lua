--[[ 
    装备宝石：精炼单元格
    @author: Awen
    @date: 2021-03-18
 ]]
local EquipmentGemInlayNewViewCell = class("EquipmentGemInlayNewViewCell", cc.TableViewCell)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemInlayNewViewCell:create(data, index)
    local ret = EquipmentGemInlayNewViewCell.new()
    Drequire("game.equipment.gem.EquipmentGemInlayNewViewCell_ui"):create(ret)
    ret:initView(data, index)
    return ret
end

function EquipmentGemInlayNewViewCell:initView(data, index)
    self:setScale(0.75)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_layerRoot:setTouchEnabled(true)
    self.ui.m_layerRoot:registerScriptTouchHandler(onTouch)
    self.ui.m_layerRoot:setSwallowsTouches(false)

    local maskSprite = CCLoadSprite:call("createSprite", "gem_BG_xuanzhongguang_da.png")
    maskSprite:setScale(1)
    self.ui.m_nodeSel:addChild(maskSprite)

    self:setData(data, index)
end

function EquipmentGemInlayNewViewCell:setData(data, index)
    self.m_index = index
    self.data = data
    EquipmentGemController:addGemIcon(data, self.ui.m_nodeIcon, self.ui.m_labelName, self.ui.m_labelLevel)
    local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", atoi(data.color))
    local bg = CCLoadSprite:call("createSprite", bgPath)
    CCCommonUtilsForLua:call('setSpriteMaxSize', bg, 103, true)
    self.ui.m_nodeIcon:addChild(bg, -1)

    self:setSelect(self.data.extra.isSelect)
    self:setOwner(self.data)
    self:setDischarge(self.data.extra.canDischarge)
    -- self.ui.m_nodeRecommend:setVisible(data.extra.recommend == true)
end

function EquipmentGemInlayNewViewCell:updateOwner()
    self:setOwner(self.data)
    self:setDischarge(self.data.extra.canDischarge)
end

function EquipmentGemInlayNewViewCell:setLock()
    local frameName = atoi(self.data.lock) == 0 and "ICON_suo02.png" or "ICON_suo01.png"
    local frame = CCLoadSprite:call("getSF", frameName)
    if frame then
        self.ui.m_sprLock:setSpriteFrame(frame)
    end
end

function EquipmentGemInlayNewViewCell:refresh(dict)
    if dict then
        local data = dictToLuaTable(dict)
        if data and data.uuid == self.data.uuid then
            self.data.lock = data.lock
            if atoi(self.data.lock) == 1 then
                if self.data.extra.isSelect then
                    self.data.extra.isSelect = false
                    local dict = CCDictionary:create()
                    dict:setObject(CCBool:create(self.data.extra.isSelect), "op")
                    dict:setObject(CCString:create(self.data.refine), "refine")
                    CCSafeNotificationCenter:postNotification("EquipmentGemRefineView:updateTempAdd", dict)
                end
            end
            self:setLock()
            self:setSelect(self.data.extra.isSelect)
        end
    end
end

function EquipmentGemInlayNewViewCell:onEnter()
    registerScriptObserver(self, self.refresh, "EquipmentGemInlayNewViewCell:refresh")
end

function EquipmentGemInlayNewViewCell:onExit()
    unregisterScriptObserver(self, "EquipmentGemInlayNewViewCell:refresh")
end

function EquipmentGemInlayNewViewCell:onClickBtnLock()
    require("game.equipment.gem.EquipmentGemCommand").reqLock(self.data.uuid, atoi(self.data.lock) == 0 and 1 or 0)
end

function EquipmentGemInlayNewViewCell:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    return isTouchInsideVis(self.ui.m_layerRoot, x, y)
end

function EquipmentGemInlayNewViewCell:onTouchMoved(x, y)
end

function EquipmentGemInlayNewViewCell:onTouchEnded(x, y)
    if type(x) ~= "number" then
        return
    end

    if self.data.extra.isSelect then
        return
    end

    if isTouchInsideVis(self.ui.m_layerRoot, self.touchX, self.touchY) and isTouchInsideVis(self.ui.m_layerRoot, x, y) then
        self.data.extra.isSelect = not self.data.extra.isSelect
        self:setSelect(self.data.extra.isSelect)

        local dict = CCDictionary:create()
        dict:setObject(CCInteger:create(self.m_index), "index")
        CCSafeNotificationCenter:postNotification("EquipmentGemInlayNewViewCell:Selcet", dict)
    end
end

function EquipmentGemInlayNewViewCell:setSelect(select)
    self.ui.m_nodeSel:setVisible(select)
end

function EquipmentGemInlayNewViewCell:setOwner(data)
    self.ui.m_yesSpr:setVisible(false)
    self.ui.m_heroNode:setVisible(false)
    if not data.pos or tonumber(data.pos) <= 0 then
        return
    end
    if not data.equipUuid or  data.equipUuid == "" then
        return
    end
    local info = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", data.equipUuid)
    if not info then
        return
    end
    local heroId = info:call("getHeroId")
    if heroId and heroId ~= "" then
        self.ui.m_heroNode:setVisible(true)
        local heroHeadPic = HeroManager.getHeroHeadPicName(heroId)
        self:setHeroPic(heroHeadPic)
    else
        if EquipmentGemController:isOnPlayer(data.equipUuid) then
            self.ui.m_yesSpr:setVisible(true)
        else
            local iconName = info:call("getIcon")..".png"	
            self:setHeroPic(iconName)
        end
    end
end

function EquipmentGemInlayNewViewCell:setHeroPic(pic)
    self.ui.m_heroNode:setVisible(true)
    local spr = CCLoadSprite:createSprite(pic)
    spr:setScale(0.4)
    self.ui.m_heroPicNode:removeAllChildren()
    self.ui.m_heroPicNode:addChild(spr)
end

function EquipmentGemInlayNewViewCell:setDischarge(isShow)
    self.ui.m_nodeOwenr:setVisible(not isShow)
    self.ui.m_nodeLabel:setVisible(isShow)
end

function EquipmentGemInlayNewViewCell:refreshDischarge()
    self:setDischarge(self.data.extra.canDischarge)
end

return EquipmentGemInlayNewViewCell