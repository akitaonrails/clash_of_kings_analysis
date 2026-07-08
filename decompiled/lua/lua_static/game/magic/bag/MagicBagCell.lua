local MagicBagCell = class("MagicBagCell", function()
    return cc.Layer:create()
end)

function MagicBagCell:create(idx)
    local ret = MagicBagCell.new()
    Drequire("game.magic.bag.MagicBagCell_ui"):create(ret)
    return ret
end

function MagicBagCell:refreshCell(info , idx)
    self.pic_nodes = {self.ui.m_picNode1, self.ui.m_picNode2, self.ui.m_picNode3, self.ui.m_picNode4}
    self.num_labels = {self.ui.m_numLabel1, self.ui.m_numLabel2, self.ui.m_numLabel3, self.ui.m_numLabel4}
    self.pic_BGs = {self.ui.m_picBG1, self.ui.m_picBG2, self.ui.m_picBG3, self.ui.m_picBG4}
    self.item_nodes = {self.ui.m_itemNode1, self.ui.m_itemNode2, self.ui.m_itemNode3, self.ui.m_itemNode4}
	self.m_info = info
    self.m_idx = idx
    self.m_touchedItemIndex = -1
    self.m_itemIdVec = string.split(self.m_info.itemIdStr, "|")
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end

    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)

    self:setData()
    self:setTouchedStatus()
end

function MagicBagCell:setData(  )
    for i=1, 4 do
        self.item_nodes[i]:setVisible(false)
    end
    for i=1, #self.m_itemIdVec do 
        local color = tonumber(CCCommonUtilsForLua:getPropByIdGroup("goods", self.m_itemIdVec[i],"color"))
        local bgPicName = CCCommonUtilsForLua:call("getToolBgByColor", color)
        local bg = CCLoadSprite:call("createSprite", bgPicName)
        local icon = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:getPropByIdGroup("goods", self.m_itemIdVec[i],"icon")..".png", CCLoadSpriteType_GOODS)
        self.pic_nodes[i]:addChild(bg)
        self.pic_nodes[i]:addChild(icon)
        local tInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.m_itemIdVec[i]))
        if tInfo then 
            self.num_labels[i]:setString(tostring(tInfo:call("getCNT")))
        end
        self.item_nodes[i]:setVisible(true)
    end
end

function MagicBagCell:setDesData(  )
    local desItemId = self.m_itemIdVec[self.m_touchedItemIndex]
    local name = CCCommonUtilsForLua:getPropByIdGroup("goods", desItemId, "name")
    self.ui.m_nameLabel:setString(getLang(name))
    local des = CCCommonUtilsForLua:getPropByIdGroup("goods", desItemId, "description")
    self.ui.m_desLabel:setString(getLang(des))
    if CCCommonUtilsForLua:getPropByIdGroup("goods", desItemId, "type2") == "52" then --魔力水晶不显示使用按钮
        self.ui.m_useBtn:setVisible(false)
    else
        self.ui.m_useBtn:setVisible(true)
    end
end


function MagicBagCell:setTouchedStatus(  )
    if self.m_info.touchedCellIndex ~= nil then
        if self.m_info.touchedCellIndex == self.m_idx then 
            self.m_touchedItemIndex = self.m_info.touchedItemIndex
            self.ui.m_selectSpr:setVisible(true)
            self.ui.m_desNode:setVisible(true)
            self.ui.m_useBtn:setEnabled(true)
            self.ui.m_selectSpr:setPositionX(self.pic_BGs[self.m_touchedItemIndex]:getPositionX())
            self.ui.m_arrowSpr:setPositionX(self.pic_BGs[self.m_touchedItemIndex]:getPositionX())
            self.ui.m_itemsNode:setPositionY(230)
            self:setDesData()   
        else
            self.ui.m_itemsNode:setPositionY(0)
            self.ui.m_selectSpr:setVisible(false)
            self.ui.m_desNode:setVisible(false)
            self.ui.m_useBtn:setEnabled(false)
        end
    end
end

function MagicBagCell:onClickUseBtnClick()
    local useItemId = self.m_itemIdVec[self.m_touchedItemIndex]
    local type2 = CCCommonUtilsForLua:getPropByIdGroup("goods", useItemId, "type2")
    CCSafeNotificationCenter:call("postNotification","guide_index_change", CCString:create("Magic_Bag_use"))
    if type2 == "50" then -- 魔法碎片
        local skillId = CCCommonUtilsForLua:getPropByIdGroup("goods", useItemId, "para1")
        local view = Drequire("game.magic.skill.MagicSkillView"):create(skillId)
        PopupViewController:addPopupInView(view)
    elseif type2 == "51" then -- 水晶球
        if CCCommonUtilsForLua:isFunOpenByKey("magic_skill") then
            local view = Drequire("game.magic.LuckDraw.MagicLuckDrawView").create()
            PopupViewController:call("addPopupInView", view)
        end
    elseif type2 == "52" then -- 魔力水晶

    end    

end

function MagicBagCell:onEnter(  )
end

function MagicBagCell:onExit( )
end

function MagicBagCell:onTouchBegan( x,y )
    for i=1, #self.m_itemIdVec do
        if isTouchInside(self.pic_BGs[i],x,y) then
            local pobj = CCDictionary:create()
            pobj:setObject(CCInteger:create(self.m_idx), "touchedCellIndex")
            pobj:setObject(CCInteger:create(i),"touchedItemIndex")
            CCSafeNotificationCenter:postNotification("MagicBag_Cell_Touched",pobj)
            CCSafeNotificationCenter:call("postNotification","guide_index_change", CCString:create("Magic_Bag_first"))
        end
    end
    return true
end

function MagicBagCell:onTouchMoved( x,y )
    
end

function MagicBagCell:onTouchEnded( x,y )
    
end


return MagicBagCell