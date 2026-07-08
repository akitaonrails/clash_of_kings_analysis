--[[
Description: 背包cell
Author: HanXiaoQiang
Date: 2020-08-12 15:59:51
LastEditTime: 2020-08-13 11:26:03
LastEditors: HanXiaoQiang
--]]

local SwordPartBagCell = class("SwordPartBagCell", cc.Layer)
local CONST_DATA = Drequire("game.swordOfKnight.models.SwordOfKnightConstData")

function SwordPartBagCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SOKSwordPartBagCell.ccbi",0,nil,true,{"onClickOpenBtn"})
end

function SwordPartBagCell:refreshCell(info , idx)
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

function SwordPartBagCell:setData(  )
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

function SwordPartBagCell:setDesData(  )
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


function SwordPartBagCell:setTouchedStatus(  )
    if self.m_info.touchedCellIndex ~= nil then
        if self.m_info.touchedCellIndex == self.m_idx then 
            self.m_touchedItemIndex = self.m_info.touchedItemIndex
            self.ui.m_selectSpr:setVisible(true)
            self.ui.m_desNode:setVisible(true)
            self.ui.m_useBtn:setEnabled(true)
            self.ui.m_selectSpr:setPositionX(self.item_nodes[self.m_touchedItemIndex]:getPositionX())
            self.ui.m_arrowSpr:setPositionX(self.item_nodes[self.m_touchedItemIndex]:getPositionX())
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

function SwordPartBagCell:onClickUseBtnClick()
    local useItemId = self.m_itemIdVec[self.m_touchedItemIndex]
    local type2 = CCCommonUtilsForLua:getPropByIdGroup("goods", useItemId, "type2")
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

function SwordPartBagCell:onEnter(  )
end

function SwordPartBagCell:onExit( )
end

function SwordPartBagCell:onTouchBegan( x,y )
    self.touchPoint = ccp(x,y)    
    return true
end

function SwordPartBagCell:onTouchMoved( x,y )
    
end

function SwordPartBagCell:onTouchEnded( x,y )
    for i=1, #self.m_itemIdVec do
        if isTouchInside(self.pic_BGs[i],x,y) and ccpDistance(self.touchPoint, ccp(x,y)) < 10 then
            local pobj = CCDictionary:create()
            pobj:setObject(CCInteger:create(self.m_idx), "touchedCellIndex")
            pobj:setObject(CCInteger:create(i),"touchedItemIndex")
            gNotifierCenter:trigger(CONST_DATA.NOTIFI.Bag_Cell_Touched,pobj)
        end
    end
    self.touchPoint = nil
end


return SwordPartBagCell
