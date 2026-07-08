local FactionFallMaterialBoxPopView =class('FactionFallMaterialBoxPopView',
    function()
        return PopupBaseView:create()
    end
)

function FactionFallMaterialBoxPopView:create(data)   
    local view = FactionFallMaterialBoxPopView.new()
    Drequire('game.NewWorld.fallMaterial.FactionFallMaterialBoxPopView_ui'):create(view, 0)
    if view:initView(data) == false then
        return nil
    end
    return view
end

function FactionFallMaterialBoxPopView:initView(data)
    self.data = data  
    self.cityIndex = data.cityIndex
    self.ctrl =  require("game.NewWorld.fallMaterial.FactionFallMaterialBoxCtr").getInstance()	
    self.fCtrl = require("game.NewWorld.FactionController").getInstance()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer, -1)

    local function touchHandle(eventType, x, y)
        if eventType == 'began' then
            return self:onTouchBegan(x, y)
        elseif eventType == 'moved' then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(true)
    self:setData()
    self:setParticle()

    return true
end

function FactionFallMaterialBoxPopView:setData()
    local cityInfo = WorldController:call('getCityInfoByIndex', self.cityIndex)
    if not cityInfo then return end
    self.m_cityInfo = cityInfo
    local luaMap = cityInfo:call("getLuaMap")
    self.materialId = luaMap.materialId or ''
    self.materialClashIndex = luaMap.clashIndex or ''
   
    local cfgData = self.ctrl:getFallMaterialCfgById(self.materialId)
    if not cfgData then
        return
    end
    self.materialType = atoi(cfgData.restoreType)
    self.ui.m_lbTitle:setString(getLang(cfgData.name))
    self.ui.m_lbDesc2:setString(getLang(cfgData.desc))

    if cfgData.pic then
        local pic = CCLoadSprite:call('createSprite', string.format("%s.png", cfgData.pic))
        pic:setScale(0.9)
        self.ui.m_iconNode:addChild(pic)
    end
    self.addScore = luaMap.addScore or ''
    self.addDefence = luaMap.addDefence or ''
    self:updateDetail()
    local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
    if not string.isNilOrEmpty(luaMap.serverId) and atoi(luaMap.serverId) ~= selfServerId then
        self.ui.m_btn:setEnabled(false)
    end
end

function FactionFallMaterialBoxPopView:setParticle()
    for i = 1, 4 do
        local particle1 = ParticleController:call('createParticle', string.format('UiFire_%d', i))
        self.ui.m_fireNode1:addChild(particle1)
        local particle2 = ParticleController:call('createParticle', string.format('UiFire_%d', i))
        self.ui.m_fireNode2:addChild(particle2)
    end
end

function FactionFallMaterialBoxPopView:checkCanAttack()
    local state = true
    if self.materialType == self.ctrl.RestoreType.Medicament then
        state = self.collectPotion < self.collectPotionMax
    end
    return state
end

function FactionFallMaterialBoxPopView:onAttackButton()
    if not self:checkCanAttack() then
        CCCommonUtilsForLua:call('flyHint', '', '', getLang('52661606'))
        return
    end
    local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")  
    for k, v in pairs(marchInfo) do       
        if v:getProperty("ownerType") == PlayerType.PlayerSelf  and  v:getProperty("marchType") == self.data.matchType then                 
            CCCommonUtilsForLua:call('flyHint', '', '', getLang('670706'))
            return
        end        
    end
    local cityIndex = self.data.cityIndex
    local matchType = self.data.matchType
    local function doGoBox(  )
        self.ctrl:reqMaterialBoxCmd(cityIndex, matchType)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        if not self.ctrl:checkFallMaterialGet(self.materialClashIndex) then
            doGoBox()
        else
            YesNoDialog:call("show", warningTips, cc.CallFunc:create(doGoBox))
        end
    else
        doGoBox()
    end
    self:call('closeSelf')
end

function FactionFallMaterialBoxPopView:updateDetail()
    local desc1 = ""
    local desc2 = ""
    if self.materialType == self.ctrl.RestoreType.Medicament then
        self.collectPotionMax = self.m_detailData and tonumber(self.m_detailData.collectPotionMax) or 0
        self.collectPotion = self.m_detailData and tonumber(self.m_detailData.collectPotion) or 0
        if self.m_detailData then
            local cfgData = self.ctrl:getFallMaterialCfgById(self.materialId)
            local potionNum = self.m_detailData.potionNum or 0
            local recoverX = self.m_detailData.recoverX or 0
            local recoverY = self.m_detailData.recoverY or 0
            local recoverYPer = recoverY / 100
            -- local name = getLang(cfgData.name) or ""
            desc1 = getLang("52661603",recoverX,recoverYPer)
            desc2 = getLang("52661604",name)..potionNum
        end
        self.ui.m_lbDesc3:setString(getLang("52661605",self.collectPotion,self.collectPotionMax))
        self.ui.m_btn:setEnabled(self:checkCanAttack())
        self.ui.m_lbReward1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        self.ui.m_lbRewardTips:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        self.ui.m_lbTitle1:setVisible(false)
    else
        desc1 = getLang("52660532",self.addScore)
        desc2 = getLang("52660533",self.addDefence)
    end
    self.ui.m_lbReward1:setString(desc1)
    self.ui.m_lbRewardTips:setString(desc2)
end

function FactionFallMaterialBoxPopView:onWorldDetail( dict )
	if dict == nil then return end
    dict = tolua.cast(dict, "CCDictionary")
    local data = dictToLuaTable(dict)
    self.m_detailData = data
    self:updateDetail()
end

function FactionFallMaterialBoxPopView:onEnter()
    if self.data.msg then
        registerScriptObserver(self, self.setData, self.data.msg)     
    end
    if self.materialType == self.ctrl.RestoreType.Medicament then
        registerScriptObserver(self, self.onWorldDetail, "GET_WORLD_DETAIL_CMD_BACK")
        local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
        local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
        cmd:send()
    end
end

function FactionFallMaterialBoxPopView:onExit()
    if self.data.msg then
       unregisterScriptObserver(self, self.data.msg)   
    end
    if self.materialType == self.ctrl.RestoreType.Medicament then
       unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    end
end

function FactionFallMaterialBoxPopView:onTouchBegan(x, y)
    return true
end

function FactionFallMaterialBoxPopView:onTouchMoved(x, y)
end

function FactionFallMaterialBoxPopView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode, x, y) then
        self:call('closeSelf')
    end
end

return FactionFallMaterialBoxPopView
