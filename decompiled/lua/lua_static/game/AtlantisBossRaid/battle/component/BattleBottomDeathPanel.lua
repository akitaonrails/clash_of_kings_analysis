

local BattleBottomDeathPanel = class("BattleBottomDeathPanel")

function BattleBottomDeathPanel:ctor(ui, map)
    self.ui = ui
    self.tileMap = map
end

function BattleBottomDeathPanel:setCDEndTimeCallback(callback)
    self.cdEndTimeCallback = callback
end

function BattleBottomDeathPanel:initUI(userHp)
    if self.SafeHp then return end
    -- self.ui.m_hpTxt:setString(getLang("52585063"))
	self.SafeHp = Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidProgressPanle"):create(userHp)
	self.ui.m_safePNode:addChild(self.SafeHp)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_attackBtn, getLang("52585067")) --52585067 =出战
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_overBtn, getLang("52585062")) --52585062 =退出战斗


    local size = 84
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic = playerInfo:getProperty("pic")
    local name  = playerInfo:getProperty("name")
    self.ui.m_hpTxt:setString(name) 

    local picName = info_pic .. ".png"
	local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
	CCCommonUtilsForLua:setSpriteMaxSize(pic, size, false)
    self.ui.m_pHeadNodeDeath:addChild(pic)

end

function BattleBottomDeathPanel:setActive(active)
    self.active = active
    if not active then self:hideAttackEffect() end
	self.ui.m_bottomDeath:setVisible( active )

    -- if active and self.SafeHp:getHp() >= 5 then 
    --     self:showAttackEffect()
    -- end
end

function BattleBottomDeathPanel:setHp(userHp)
    --这里加一个保护机制，当 处于 回血 自动计时状态时， 外界传的新血量 小于 当前回血量的时候，不予更新
    if self.inSafeStatus and self.SafeHp:getHp()>tonumber(userHp) then return end
    self.inSafeStatus = false
    -- if not active then return end
    self.SafeHp:setHp(userHp)
    -- dump("当前死亡时的血量")
    -- dump(userHp)
end

function BattleBottomDeathPanel:setSafeCDEndTime(safeCdEndTime)
    if self.inSafeStatus then return end
    -- dump("当前死亡时的恢复时间")
    -- dump(safeCdEndTime)

    
    self.safeCdEndTime = tonumber(safeCdEndTime)
    local needUpdate = self.safeCdEndTime ~= nil and self.safeCdEndTime > 0
    self.safeCdEndTime = self.safeCdEndTime + 1 --加一秒，让客户端比服务器慢一些
    self.ui.m_deathTime:setVisible( needUpdate )
    if needUpdate then 
        self.ui.m_deathTime:setString(getLang("52585149",CC_SECTOA(self.safeCdEndTime)))
        self.SafeHp:setHp(0)
        self:startUpdate()

        self.ui.m_attackBtn:setVisible(false)
        self.ui.deathNode:setVisible(true)
    else 
        self.ui.m_attackBtn:setVisible(true)
        self.ui.deathNode:setVisible(false)
       -- self:showAttackEffect()
    end
end

function BattleBottomDeathPanel:showAttackEffect()
    if self.attackEffect ~= nil then return end
    local atlasfile = "sk_btn_effect_face.atlas"
    local jsonfile = "sk_btn_effect_face.json"
    self.attackEffect = utils.createSpineAnimation(atlasfile, jsonfile)
    --dump(_animationObj)
    if self.attackEffect then
        -- local p = self.ui.m_attackBtn:getPosition()
        -- self.attackEffect:setPosition( ccp(100,200))--ccp(self.ui.m_attackBtn:getPositionX(), self.ui.m_attackBtn:getPositionY()) )
        self.ui.m_btnEffect:addChild(self.attackEffect)
        self.attackEffect:setScaleX(1.2)
        self.attackEffect:setAnimation(0, "animation", true)
    end
end

function BattleBottomDeathPanel:hideAttackEffect()
    if self.attackEffect then 
        self.attackEffect:removeFromParent()
        self.attackEffect = nil 
    end
end

function BattleBottomDeathPanel:startUpdate()
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
    self.safeCdEndTime = math.floor(self.safeCdEndTime)
    self.oneHpTime = math.floor(self.safeCdEndTime / 4)
    -- dump("恢复时间间隔")
    -- dump(self.oneHpTime)
	self.m_entry = scheduleLuaScriptFunc(self, self.update)
    self.inSafeStatus = true
end

function BattleBottomDeathPanel:update()
    if self.safeCdEndTime >= 0 then 
        -- dump("恢复时间间隔2")
        -- dump(self.safeCdEndTime)
        -- dump(self.safeCdEndTime%self.oneHpTime)
        if self.safeCdEndTime%self.oneHpTime == 0 then 
            self.SafeHp:setHp( self.SafeHp:getHp() + 1)
            self.tileMap:setHpWithUid( PlayerInfoController:getUid(),self.SafeHp:getHp() )
        end
        self.ui.m_deathTime:setString(getLang("52585149",CC_SECTOA(self.safeCdEndTime))) --CC_SECTOA(self.attackCdEndTime) )
        self.safeCdEndTime = self.safeCdEndTime  - 1
    else
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
        self.SafeHp:setHp( 5 )
        --倒计时结束，重新请求网络
        if self.cdEndTimeCallback~= nil then self.cdEndTimeCallback() end

        self.ui.m_attackBtn:setVisible(true)
        self.ui.deathNode:setVisible(false)
    end
end

function BattleBottomDeathPanel:Destroy()
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
    self.cdEndTimeCallback = nil
end

return BattleBottomDeathPanel