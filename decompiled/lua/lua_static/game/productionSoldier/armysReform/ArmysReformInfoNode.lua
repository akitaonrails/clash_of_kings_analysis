local ArmysReformInfoNode = class("ArmysReformInfoNode",cc.Layer)
local FactionCtrlIns = require("game.NewWorld.FactionController").getInstance()
ccb["ArmysReformInfoNodeJS"] = ccb["ArmysReformInfoNodeJS"] or {}
function ArmysReformInfoNode:create()
    local node = ArmysReformInfoNode.new()
    Drequire("game.productionSoldier.armysReform.ArmysReformInfoNode_ui"):create(node, 0)
    if node:initInfo() then
        return node
    end
end

function ArmysReformInfoNode:initInfo()
    local function TouchEvent(eventType,x,y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(false)
    self.animationManager = ccb["ArmysReformInfoNodeJS"]["mAnimationManager"]
    self.ctl = DataController.ArmyReformController
    return true
end

function ArmysReformInfoNode:onEnter()
    self.animationManager:runAnimationsForSequenceNamed("loop")
end

function ArmysReformInfoNode:onExit()

end

function ArmysReformInfoNode:onTouchBegan(x,y)
    self.onTouchPos = ccp(x,y)
    if isTouchInside(self.ui.m_halfBlackLayer1,x,y) then
        return true
    elseif isTouchInside(self.ui.m_halfBlackLayer2,x,y) then
        return true
    end    
end

function ArmysReformInfoNode:onTouchMoved(x,y)

end

function ArmysReformInfoNode:onTouchEnded(x,y)
    if isTouchInside(self.ui.m_halfBlackLayer1,x,y) and ccpDistance(self.onTouchPos,ccp(x,y)) < 10  then
        self:onClickNode(1)
    elseif isTouchInside(self.ui.m_halfBlackLayer2,x,y) and ccpDistance(self.onTouchPos,ccp(x,y)) < 10 then
        self:onClickNode(2)
    end
end

function ArmysReformInfoNode:onClickNode(index)
    if self.selectIndex and self.selectIndex == index then
        return
    end
    self.selectIndex = index
    self.ui["m_halfBlackLayer"..index]:setVisible(false)
    self.ui["m_halfBlackLayer"..(3-index)]:setVisible(true)
    self.ui["m_selectedBG"..index]:setVisible(true)
    self.ui["m_selectedBG"..(3-index)]:setVisible(false)
    
    self.parent:updateNewArmyIndex(self.selectIndex)
end

--切换士兵
function ArmysReformInfoNode:updateInfoProp(info)
    self.m_info = info
    self.selectIndex = nil
    local creatingId,queueInfo = self.ctl:getMakingingArmyId()
    local subIndex = 1 --默认选择左侧
    for k,v in pairs(self.m_info) do
        if type(k) == "number" then
            for i=1,2 do
                self.ui["m_bg"..k.."_"..i]:setVisible(false)
            end
            local type = v.type
            self.ui["m_bg"..k.."_"..type]:setVisible(true)
            local index = k
            local newArmyId = v.new_arms_id
            if newArmyId == creatingId then
                subIndex = k
            end
            local originArmyId = v.arms_id         
            self:setArmyPropInfo(originArmyId,newArmyId,index)
            local name = CCCommonUtilsForLua:getPropByIdGroup("arms",newArmyId,"name")
            self.ui["m_name"..index]:setString(getLang(name))
            local buffStr = getLang(v.effectdialogid,v.effectvalue)
            self.ui["m_newEff"..index]:setString(buffStr)

            if self.ui["m_newEff"..index]:getContentSize().width > 260 then
                self.ui["m_newEff"..index]:setVisible(false)
                self.ui["m_newMqEff"..index]:setVisible(true)
                self.ui["m_newMqEff"..index]:setString(buffStr)
            else
                self.ui["m_newEff"..index]:setVisible(true)
                self.ui["m_newMqEff"..index]:setVisible(false)
            end
        end
    end
    self:onClickNode(subIndex)
end

--整理兵种信息
function ArmysReformInfoNode:setArmyPropInfo(originArmyId,newArmyId,index)
    self.ui["m_unLockNode"..index]:setVisible(false)
    self.ui["m_propNode"..index]:setVisible(true)    
    self.ui["m_addLabelNode"..index]:removeAllChildren()
    self.ui["m_soldirePicNode"..index]:removeAllChildren()    
    local newArmyInfo = GlobalData:call("getArmyInfoById", newArmyId)
    local originArmyInfo = GlobalData:call("getArmyInfoById", originArmyId)
    if(newArmyInfo == nil or originArmyInfo == nil)then
        self.ui["m_unLockNode"..index]:setVisible(true)
        self.ui["m_propNode"..index]:setVisible(false)
        return
    end
    local function adjustLabel(label1,label1DialogId,label2,key,showPercent)
        label1:setString(getLang(label1DialogId)..": ")
        local newValue = newArmyInfo:getProperty(key)
        local format = showPercent and "%.1f" or "%d"
        label2:setString(string.format(format,newValue))
        local oldValue = originArmyInfo:getProperty(key)
        local addValue = tonumber(newValue) - tonumber(oldValue)        
        if addValue ~= 0 then
            local color = cc.c3b(124,230,87)
            local txt = string.format("+"..format,addValue)
            if addValue < 0 then
                color = cc.c3b(222,20,20)
                txt = string.format("-"..format,addValue)
            end
            local addLabel = cc.Label:create()
            addLabel:setAnchorPoint(cc.p(0, 0.5))
            addLabel:setSystemFontSize(16)        
            addLabel:setColor(color)
            addLabel:setString(txt)
            local pos = ccp(label2:getPositionX(),label2:getPositionY())
            addLabel:setPosition(ccp(pos.x + 80,pos.y))
            self.ui["m_addLabelNode"..index]:addChild(addLabel)
        end
    end
    -- /*各项属性*/
    adjustLabel(self.ui["m_power"..index],"105034",self.ui["m_powerValue"..index],"power",true)
    adjustLabel(self.ui["m_attack"..index],"103600",self.ui["m_attackValue"..index],"attack",false)
    adjustLabel(self.ui["m_defence"..index],"103601",self.ui["m_defenceValue"..index],"defence",false)
    adjustLabel(self.ui["m_health"..index],"103605",self.ui["m_healthValue"..index],"health",false)
    adjustLabel(self.ui["m_speed"..index],"103602",self.ui["m_speedValue"..index],"speed",false)
    adjustLabel(self.ui["m_weight"..index],"103604",self.ui["m_weightValue"..index],"load",false)
    adjustLabel(self.ui["m_food"..index],"103606",self.ui["m_foodValue"..index],"upkeep",true)
    
    --test
    local icon = SoldierIconCell:call("create", originArmyInfo:call("getBodyIcon"), 450,originArmyId,true,0,false)
    if icon then
        icon:setScaleX(-1)
        self.ui["m_soldirePicNode"..index]:addChild(icon)
    end
end

function ArmysReformInfoNode:refreshLimit()
    if not self.m_info[1] or not self.m_info[2] then return end
	ArmyController:call("getInstance"):call("makeRefreshLimitArmy")

    local newArmyId1 = self.m_info[1].new_arms_id
    local newArmyId2 = self.m_info[2].new_arms_id
    local curNum = self.parent:getMixTypeCurNum()
	local limit = self.parent:getMixTypeLimitNum()

	self.ui.m_limitTxt:setString(CC_ITOA_K(curNum) .. "/" .. CC_ITOA_K(limit))
    local factionDonateTbl = FactionCtrlIns:getFactionDonateData()
    if not table.isNilOrEmpty(factionDonateTbl) then
        local donateNum = atoi(factionDonateTbl[newArmyId1]) + atoi(factionDonateTbl[newArmyId2])
        if donateNum > 0 then
            local limtStr = string.join("",CC_ITOA_K(curNum - donateNum),"+",CC_ITOA_K(donateNum),"/",CC_ITOA_K(limit))
            self.ui.m_limitTxt:setString(limtStr)
        end
    end

    local armyInfo1 = GlobalData:call("getArmyInfoById", newArmyId1)
    local armyInfo2 = GlobalData:call("getArmyInfoById", newArmyId2)
    if armyInfo1 and armyInfo2 then
        local count1 = armyInfo1:getProperty("free")
        self.ui.m_ownLabel1:setString(getLang("190398") .. ":" .. CC_CMDITOA(count1))

        local count2 = armyInfo2:getProperty("free")
        self.ui.m_ownLabel2:setString(getLang("190398") .. ":" .. CC_CMDITOA(count2))
    end
end

function ArmysReformInfoNode:playSpineAni()
    local aniName = (self.selectIndex == 1) and "red" or "blue"
    local function remove() self:delSpineAni() end
    local shengjiSpine = self.ctl:getSpineAni("shengji_" .. aniName, remove)
    if shengjiSpine then
        shengjiSpine:setScale(0.8)
        self.ui["m_" .. aniName .. "Spine"]:addChild(shengjiSpine)
    end
end

function ArmysReformInfoNode:delSpineAni()
    self.ui.m_redSpine:removeAllChildren()
    self.ui.m_blueSpine:removeAllChildren()
end

return ArmysReformInfoNode