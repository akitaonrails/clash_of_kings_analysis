NewEquipDrawView = class("NewEquipDrawView", function() return PopupBaseView:call("create") end)
NewEquipDrawView.__index = NewEquipDrawView
ccb["NewEquipDrawView"] = ccb["NewEquipDrawView"] or {}
-- 0 = 武器
-- 1 = 头盔
-- 2 = 衣服（万能装备）
-- 3 = 裤子
-- 4 = 鞋子
-- 5 = 戒指
-- 6 = 套装（龙晶）

ParticleType = {
    Draw = 1,
    Fly = 2,
    Effect = 3, 
}
local posYScale = 1
local posXScale = 1
local behideScreenPosX = -999
local EQUIP_CREATE_END = "equip.create.end"
function NewEquipDrawView:create(tbl)
    local ret = NewEquipDrawView.new()
    Drequire("game.equipment.NewEquip.NewEquipDrawView_ui"):create(ret, 1)
    if ret:initView(tbl) == false then
        return nil
    end
    return ret
end

function NewEquipDrawView:initView(tbl)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self:setHDPanelFlag(true)

    self.m_beginTime = 0
    self.m_endTime = 0
    self.m_deltaTime = 0
    self.m_prePos = cc.p(0, 0)
    self.m_isFinishDraw = false

    local winsize = cc.Director:getInstance():getIFWinSize()
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        posYScale = winsize.height / 852
        posXScale = winsize.width / 640
    end

    --解析tbl
    self.m_data = {}
    self.m_uuid = ""
    self.m_qItemId = ""
    self.m_vector = {}
    self.m_gold = 0
    self.m_createMulti = 1
    self.m_stoneId = ""
    if tbl then
        self.m_data = tbl
        self.m_uuid = self.m_data.uuid
        self.m_qItemId = self.m_data.itemId
        self.m_vector = self.m_data.tools
        if tbl.gold then
            self.m_gold = tonumber(tbl.gold)
        end
        self.m_createMulti = self.m_data.rate
        self.m_stoneId = self.m_data.stoneId
    end
    self.ui.m_buffLabel:setVisible(false)
    local name = CCCommonUtilsForLua:call("getPropById", tostring(self.m_qItemId), "name")
    self.ui.m_nameLabel:setString(getLang(name))
    local level = CCCommonUtilsForLua:call("getPropById", tostring(self.m_qItemId), "level")
    self.ui.m_lvLabel:setString(getLang("102272" , level))
    self.ui.m_detailLabel:setString(getLang("221009"))
    --icon
    local icon = CCCommonUtilsForLua:call("getPropById", tostring(self.m_qItemId), "icon")
    local suitIcon = CCLoadSprite:call("createSprite", icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
    self.ui.m_iconNode:removeAllChildren()
    if suitIcon then
        self.ui.m_iconNode:addChild(suitIcon)
        CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 100, true)
    end
    return true;
end

function NewEquipDrawView:createParticle( particleType )
     --particle
    if particleType == ParticleType.Draw then
        self.m_parDraw0 = ParticleController:call("createParticle", "NewEquipDrawParticle")
        self:removeChildByTag(0)
        self:addChild(self.m_parDraw0)
        self.m_parDraw0:setPosition(cc.p(behideScreenPosX , 0))
        self.m_parDraw0:setContentSize(cc.size(9999, 9999))
        self.m_parDraw0:setTag(0)

        self.m_parDraw1 = ParticleController:call("createParticle", "NewEquipDrawParticle")
        self:removeChildByTag(1)
        self:addChild(self.m_parDraw1)
        self.m_parDraw1:setPosition(cc.p(behideScreenPosX , 0))
        self.m_parDraw1:setContentSize(cc.size(9999, 9999))
        self.m_parDraw1:setTag(1)

        self.m_parDraw2 = ParticleController:call("createParticle", "NewEquipDrawParticle")
        self:removeChildByTag(2)
        self:addChild(self.m_parDraw2)
        self.m_parDraw2:setPosition(cc.p(behideScreenPosX , 0))
        self.m_parDraw2:setContentSize(cc.size(9999, 9999))
        self.m_parDraw2:setTag(2)

        self.m_parDrawStar = ParticleController:call("createParticle", "NewEquipDrawParticleStar")
        self:removeChildByTag(3)
        self:addChild(self.m_parDrawStar)
        self.m_parDrawStar:setPosition(cc.p(behideScreenPosX , 0))
        self.m_parDrawStar:setContentSize(cc.size(9999, 9999))
        self.m_parDrawStar:setTag(3)
    elseif particleType == ParticleType.Fly then
        self.m_parFly = ParticleController:call("createParticle", "NewEquipFlyParticle")
        self:removeChildByTag(4)
        self:addChild(self.m_parFly)
        self.m_parFly:setPosition(cc.p(self.m_prePos.x / posXScale , self.m_prePos.y / posYScale ))
        self.m_parFly:setContentSize(cc.size(9999, 9999))
        self.m_parFly:setTag(4)
        --action
        local picNodePos = self.ui.m_iconNode:convertToWorldSpace(cc.p(0 , 0))
        picNodePos = cc.p(picNodePos.x / posXScale , picNodePos.y / posYScale)
        local flyMove = cc.MoveTo:create(1 , picNodePos)
        local function callback( )
            self.animationManager = ccb["NewEquipDrawView"]["mAnimationManager"]
            self.animationManager:runAnimationsForSequenceNamed("Default")
        end
        local func = cc.CallFunc:create(callback)
        self.m_parFly:runAction(cc.Sequence:create(flyMove, cc.Hide:create(),func))
    elseif particleType == ParticleType.Effect then
        -- self.m_parEffect = ParticleController:call("createParticle", "NewEquipEffectParticle")
        -- self.m_parEffect = ParticleController:call("createParticle", "NewEquipDrawParticle1")
        -- self:removeChildByTag(4)
        -- self:addChild(self.m_parEffect)
        -- self.m_parEffect:setPosition(cc.p(324 , 724))
        -- self.m_parEffect:setContentSize(cc.size(9999, 9999))
        -- self.m_parEffect:setTag(4)
    end

end

function NewEquipDrawView:onTouchBegan(x, y)
    if self.m_isFinishDraw then
        return false
    else
        self.m_beginTime = CCCommonUtilsForLua:call("getLocalTime")
        self.m_endTime = self.m_beginTime + EquipmentController.m_drawTimeMax * 1000
        self:createParticle(ParticleType.Draw)
        self.m_parDraw0:setPosition(cc.p(x / posXScale , y / posYScale))
        self.m_parDrawStar:setPosition(cc.p(x / posXScale , y / posYScale))
        self.m_prePos = cc.p(x , y)
        return true
    end
end

function NewEquipDrawView:onTouchMoved(x, y)
    if self.m_isFinishDraw then
        return
    end
    local tempPrePos = cc.p(x , y)
    local par1Pos = cc.p(999 , 0)
    local par2Pos = cc.p(999 , 0)
    local distance = cc.pGetDistance(self.m_prePos, cc.p(x , y))
    if distance > EquipmentController.m_drawDeltPix and self.m_prePos.x ~= x and self.m_prePos.y ~= y then
        local deltX = math.abs((self.m_prePos.x - x) / distance)
        local deltY = math.abs((self.m_prePos.y - y) / distance)
        local moveX = EquipmentController.m_drawDeltPix * deltX
        local moveY = EquipmentController.m_drawDeltPix * deltY
        if self.m_prePos.x - x > 0  then
            moveX = -moveX
        end
        if self.m_prePos.y - y > 0  then
            moveY = -moveY
        end
        par1Pos = cc.pAdd(self.m_prePos , cc.p(moveX / 3 , moveY / 3))
        par2Pos = cc.pAdd(self.m_prePos , cc.p(moveX / 3 * 2 , moveY / 3 * 2))
        self.m_prePos = cc.pAdd(self.m_prePos , cc.p(moveX , moveY))
    else
        self.m_prePos = cc.p(x , y)
    end
    self.m_parDraw0:setPosition(cc.p(self.m_prePos.x / posXScale , self.m_prePos.y / posYScale))
    self.m_parDrawStar:setPosition(cc.p(self.m_prePos.x / posXScale , self.m_prePos.y / posYScale))
    self.m_parDraw1:setPosition(cc.p(par1Pos.x / posXScale , par1Pos.y / posYScale))
    self.m_parDraw2:setPosition(cc.p(par2Pos.x / posXScale , par2Pos.y / posYScale))
end

function NewEquipDrawView:onTouchEnded(x, y)
    if self.m_isFinishDraw == false then
        self:startSendCreateEquipmentCMD(CCCommonUtilsForLua:call("getLocalTime") - self.m_beginTime)
    end
end

function NewEquipDrawView:startSendCreateEquipmentCMD(timeCount)
    self:createParticle(ParticleType.Fly)
    self.m_isFinishDraw = true
    self:setTouchEnabled(false)
    self.m_parDraw0:setPositionX(999)
    self.m_parDraw1:setPositionX(999)
    self.m_parDraw2:setPositionX(999)
    self.m_parDrawStar:setPositionX(999)
    self.m_endTime = 0
    self.m_beginTime = 0
    timeCount = math.min(EquipmentController.m_drawTimeMax*1000, math.max(timeCount, 0))

    EquipmentController:call("getInstance"):call("startCreateEquipment", self.m_uuid, self.m_qItemId, self.m_vector, self.m_gold, self.m_createMulti, tonumber(self.m_stoneId), timeCount)
    local returnBtn = UIComponent:call("getInstance"):getProperty("m_popupReturnBtn")
    returnBtn:setVisible(false)
end

function NewEquipDrawView:update(dt)
    if self.m_beginTime > 0 then
        if CCCommonUtilsForLua:call("getLocalTime") > self.m_endTime and self.m_isFinishDraw == false then
            self:startSendCreateEquipmentCMD(EquipmentController.m_drawTimeMax * 1000)
        end
    end
end

function NewEquipDrawView:getDataBack( ref )
    
    local tbl =  dictToLuaTable(ref)
    dump(tbl, "NewEquipDrawView:getDataBack")
    local bufType = tbl.bufType
    local bufValue = tbl.bufValue
    -- if tonumber(tbl.bufType == 1) then
    --     self.ui.m_buffLabel:setString(getLang("221011" , bufValue))
    -- self.ui.m_buffLabel:setString(getLang("221011" , 10))

    local xmlData = CCCommonUtilsForLua:getGroupByKey("drawRandom")
    for k,v in pairs(xmlData) do
        if tonumber(v.type) == tonumber(bufType) then
            if tonumber(v.percent) == 1 then
                self.ui.m_buffLabel:setString(getLang(v.dialog , tostring(bufValue) .. "%"))
            else
                self.ui.m_buffLabel:setString(getLang(v.dialog , bufValue))
            break
            end
        end
    end


    self.ui.m_buffLabel:setVisible(true)
    self:createParticle(ParticleType.Fly)
    local function callback( )
        PopupViewController:call("removeAllPopupView")
    end
    local func = cc.CallFunc:create(callback)
    local delay = cc.DelayTime:create(3)
    self.ui.m_buffLabel:runAction(cc.Sequence:create(delay, func))
end
function NewEquipDrawView:onEnter()
    UIComponent:call("showPopupView", 1)
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    registerScriptObserver(self, self.getDataBack, "equip.draw.end")
end

function NewEquipDrawView:onExit()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
    unregisterScriptObserver(self, "equip.draw.end")
end

-- function NewEquipDrawView:onRewardBtnClick(  )
    -- self:call("closeSelf")
-- end

return NewEquipDrawView
