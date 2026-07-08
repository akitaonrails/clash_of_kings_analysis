--[[
    QuickEquipmentDetailCrownCell_v2020
    一键换装 - 神器Cell
]]

local QuickEquipmentDetailCrownCell_v2020 = class("QuickEquipmentDetailCrownCell_v2020", cc.Layer)
local CrownManager = require("game.crown.CrownManager")

function QuickEquipmentDetailCrownCell_v2020:create(callback)
    local ret = QuickEquipmentDetailCrownCell_v2020.new()
    if CrownManager.isOpenDominion() then
        Drequire("game.crown.CrownSmallCell2023_ui"):create(ret)
    else
        Drequire("game.crown.CrownSmallCell_ui"):create(ret)
    end
    if ret:initView(callback) then
        return ret
    end
end

function QuickEquipmentDetailCrownCell_v2020:initView(callback)
    self.m_callback = callback
    self.ui.m_sprRedPoint:setVisible(false)
    return true
end

function QuickEquipmentDetailCrownCell_v2020:refreshCell(info, selectCrown, resonanceStr)
    self.info = info
    self.m_selectCrown = selectCrown
    self.isDominionLock = false
    if CrownManager.isOpenDominion() then
        local dominionState = CrownManager.getDominiStateByCrownId(info.crownId)
        self.isDominionLock = (dominionState == nil or dominionState == CrownManager.DominionType.LOCK)
    end
    self.ui.m_iconBoxNode:removeAllChildren()
    local picFrame = CCLoadSprite:call("getSF", info.crownSmallPic)
    local pic = nil
    if picFrame then
        pic = cc.Sprite:createWithSpriteFrame(picFrame)
        self.ui.m_iconBoxNode:addChild(pic)
        local picGState = info.orgState == CrownManager.crownState_notHave 
        picGState = CrownManager.isOpenDominion() and self.isDominionLock or picGState
        CCCommonUtilsForLua:call("setSpriteGray", pic, picGState)
    end

    self.ui.m_nameLabel:setString(info.crownName)
    self.ui.m_statusLabel:setString(resonanceStr)
    self.ui.m_sprNomal2:setVisible(false)
    if info.usedForType == CrownManager.usedForType_Entrance then 
        self:setScale(0.8)
        self.ui.m_statusLabel:setString(info.crowState)
        local txtClr = cc.c3b(222, 222, 222)
        if info.crownId == self.m_selectCrown then 
            txtClr = cc.c3b(132, 233, 170)
        end
        self.ui.m_statusLabel:setColor(txtClr)
    end

    if CrownManager.isOpenDominion() then 
        if self.isDominionLock then
            self.ui.m_statusLabel:setString("")
        end
        self.ui.m_nameLabel:setPositionY(self.isDominionLock and -10 or -20)
        self.ui.m_lockSprite:setVisible(self.isDominionLock)
        self.ui.m_sprNormal:setVisible(info.crownId ~= self.m_selectCrown)
        self.ui.m_sprActive:setVisible(info.crownId == self.m_selectCrown)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprNormal, self.isDominionLock)

        self.ui.m_sprDetailBg:setVisible(info.usedForType == CrownManager.usedForType_Detail)
        if info.usedForType == CrownManager.usedForType_Entrance then 
        elseif info.usedForType == CrownManager.usedForType_Top then 
        else
            self.ui.m_sprNormal:setVisible(false)
            self.ui.m_sprActive:setVisible(false)
            self:initActiveSp(1)
        end
    else 
        self.ui.m_lockSprite:setVisible(info.orgState == CrownManager.crownState_notHave)
        self.ui.m_sprNormal:setVisible(info.orgState == CrownManager.crownState_notHave or info.crownId ~= self.m_selectCrown)
        self.ui.m_sprActive:setVisible(info.crownId == self.m_selectCrown)

        if info.usedForType ~= CrownManager.usedForType_Detail then 
            self:initParticles()
        end
    end

    self:updateRedPoint()
end

function QuickEquipmentDetailCrownCell_v2020:updateRedPoint()
    -- if self.info.usedForType == CrownManager.usedForType_Top 
    --     or self.info.usedForType == CrownManager.usedForType_Entrance then 
    --     self.ui.m_sprRedPoint:setVisible(CrownManager.hasRedPoint(self.info.crownId))
    -- else
    --     self.ui.m_sprRedPoint:setVisible(false)
    -- end 
end

function QuickEquipmentDetailCrownCell_v2020:initParticles()
    --粒子效果
    local tblParticle = {
            {"m_nodePar1","shenqi_1",0,0},{"m_nodePar2","shenqi_2",0,0}
        }
    for _,parInfo in pairs(tblParticle) do 
        self.ui[parInfo[1]]:removeAllChildren()
    end
    if self.info.crownId == self.m_selectCrown then
        for _,parInfo in pairs(tblParticle) do 
            local particle = ParticleController:call("createParticle", parInfo[2])
            if particle then
                self.ui[parInfo[1]]:addChild(particle)
                particle:setContentSize(99999,99999)
                particle:setPosition(parInfo[3],parInfo[4])
                if self.info.usedForType == CrownManager.usedForType_Entrance and parInfo[2] == "shenqi_1" then 
                    particle:setScale(0.85)
                end
            end
        end
    end
end

function QuickEquipmentDetailCrownCell_v2020:onEnter()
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
    registerScriptObserver(self, self.updateRedPoint, MSG_TOOL_CHANGE)
end

function QuickEquipmentDetailCrownCell_v2020:onExit()
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function QuickEquipmentDetailCrownCell_v2020:onTouchBegan(x, y)
    self.touchType = nil
    if touchInside(self.ui.m_pNodeTouchArea, x, y) then
        self.touchX = x
        self.touchY = y
        self.touchType = 1
        return true
    end
    return false
end

function QuickEquipmentDetailCrownCell_v2020:onTouchMoved(x, y)
    if self.touchType == 1 and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 10 then
        self.touchType = nil
    end
end

function QuickEquipmentDetailCrownCell_v2020:onTouchEnded(x, y)
    if self.touchType == 1 then
        if touchInside(self.ui.m_pNodeTouchArea, x, y) == true then
            if self.info then 
                if self.info.usedForType == CrownManager.usedForType_Entrance then 
                    local view = Drequire("game.crown.CrownTopView"):create()
                    PopupViewController:addPopupInView(view)
                elseif self.info.usedForType == CrownManager.usedForType_Top then 
                    local dict = CCDictionary:create() 
                    dict:setObject(CCInteger:create(tonumber(self.info.index)), 'crownIndex')
                    -- CCSafeNotificationCenter:postNotification("MSG_CrownNew2doNextViewAni",dict)

                    if self.m_callback then
                        self.m_callback(self.info.crownId)
                    end
                end
            end
        end
        self.touchType = nil
    end
end


return QuickEquipmentDetailCrownCell_v2020
