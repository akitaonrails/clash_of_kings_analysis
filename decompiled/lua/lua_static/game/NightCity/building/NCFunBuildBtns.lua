-- @Author: yanwei
-- @Date: 2021-05-13 20:28:07
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-13 20:28:07
-- 点击建筑的菜单
local NCFunBuildBtns = class('NCFunBuildBtns', cc.Layer)
local NCFunBuildBtn = class('NCFunBuildBtn', cc.Node)
local Position = {
    {cc.p(0, -16)},
    {cc.p(-52, -10), cc.p(52, -10)},
    {cc.p(-108, 2),cc.p(0, -16),cc.p(108, 2)},
    {cc.p(-149, 24),cc.p(-52, -10), cc.p(52, -10), cc.p(149, 24)},
    {cc.p(-197, 59),cc.p(-108, 2),cc.p(0, -16),cc.p(108, 2),cc.p(197, 59)},
    {cc.p(-221, 95), cc.p(-149, 24),cc.p(-52, -10), cc.p(52, -10), cc.p(149, 24), cc.p(221, 95)},
    {cc.p(-221, 95), cc.p(-149, 24),cc.p(-52, -10), cc.p(52, -10), cc.p(149, 24), cc.p(221, 95), cc.p(0, 113)},
}
ccb["NCFunBuildBtns"] = ccb["NCFunBuildBtns"] or {}
local AnimationNames = {
    Show = 'show',
    Hide = 'hide'
}

function NCFunBuildBtns:ctor()
    CCBLoadFile('NCFunBuildBtns', self)
    self:initBtnsNode()
end

function NCFunBuildBtns:initBtnsNode()
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self.m_animationMgr = ccb["NCFunBuildBtns"]["mAnimationManager"]
    self.m_animationMgr:setAnimationCompletedCallback(function ()
        self:animationComplete()
    end)
end

function NCFunBuildBtns:initBtns()
    -- 创建按钮列表
    self.m_nodeBtns:removeAllChildren()
    self.guideBtns = {} 
    self.btns = {}
    if not self.m_btnsConfig then
        return
    end
    
    self.accGoldBtn = nil
    self.m_qid = QID_MAX
    self.m_lastTime = 0
    self.m_gold = 0

    local dataList = self.m_btnsConfig:getData()
    --添加了特殊位置按钮排序处理2022.10.20---------------
    local spePosCount = self:setSortSpePos(dataList)
    -------------------------------------------------
    local posConfig = Position[#dataList - spePosCount]
    for i,v in ipairs(dataList) do
        local nodeBtn = NCFunBuildBtn:create(v)
        if v.key == "acc_gold" then
            self.accGoldBtn = nodeBtn
            self.m_qid = v.qid
            v.callback = function() self:onClickGoldAcc() end
        end
        self.m_nodeBtns:addChild(nodeBtn)
        if v.guide and not self.guideBtns[v.guide] then
            self.guideBtns[v.guide] = nodeBtn
        end
        table.insert(self.btns,nodeBtn)
        if v.specialPos then
            --按钮特殊位置设置2022.10.20
            nodeBtn:setPosition(v.specialPos)
            return
        end
        local pos = posConfig[i]
        if pos then
            nodeBtn:setPosition(pos)
        end
        
    end
end
--特殊位置按钮排序处理2022.10.20
function NCFunBuildBtns:setSortSpePos(dataList)
    --获得特殊位置按钮的数量
    local speCount = 0
    for i,v in ipairs(dataList) do
        if v.specialPos then
            speCount = speCount + 1
        end
    end
    if speCount == 0 then
        return speCount
    end
    --将特殊位置的按钮排序到后边
    table.sort(dataList,function(a,b)
        local ordera = a.specialPos and 1 or 0
        local orderb = b.specialPos and 1 or 0
        return ordera < orderb
    end)
    return speCount
end
function NCFunBuildBtns:onShow(buildingKey)
    -- 展示
    self.m_buildingKey = buildingKey
    self.m_buildId = string.format('%d', tonumber(self.m_buildingKey)/1000)
    self.m_btnsConfig = NCFunBuildController:getInstance():createBuildBtnsConfig(self.m_buildingKey)
    local buildInfo = FunBuildController:call("getFunbuildForLua", buildingKey)
    self.m_nameLabel:setString(getLang(buildInfo:getProperty('name')))
    self:initBtns()
    self:setVisible(true)
    self.m_animationMgr:runAnimationsForSequenceNamed(AnimationNames.Show)
end

function NCFunBuildBtns:onShowSpe(buildingKey)
    -- 特殊建筑按钮
    self.m_buildingKey = buildingKey
    self.m_btnsConfig = NCFunBuildController:getInstance():createSpeBuildBtnsConfig(self.m_buildingKey)
    local config = NCSpeBuildingConfig[tostring(buildingKey)]
    self.m_nameLabel:setString(getLang(config.name))
    self:initBtns()
    self:setVisible(true)
    self.m_animationMgr:runAnimationsForSequenceNamed(AnimationNames.Show)
end

function NCFunBuildBtns:onHide()
    -- 隐藏
    self.m_animationMgr:runAnimationsForSequenceNamed(AnimationNames.Hide)
end

function NCFunBuildBtns:animationComplete()
    local name = self.m_animationMgr:getLastCompletedSequenceName()
    if name == AnimationNames.Show then
        self:setVisible(true)
    else
        self:setVisible(false)
    end
end

function NCFunBuildBtns:onTouchBegan(x, y)
    -- body
    if self:isVisible() and isTouchInside(self.m_touchNode, x, y) then
        return true
    end
end

function NCFunBuildBtns:onTouchMoved(x, y)
    -- body
end

function NCFunBuildBtns:onTouchEnede(x, y)
    -- body
end

function NCFunBuildBtns:onEnterFrame(dt)
    if self.m_qid ~= QID_MAX then
        local qInfo = QueueController:call("getQueueInfoByQid", self.m_qid)
        if not qInfo then return end

        self.m_lastTime = qInfo:getProperty("finishTime") - getWorldTime()
        local qType = qInfo:getProperty("type")
        self.m_gold = CCCommonUtilsForLua:call("getGoldByTime", self.m_lastTime, qType)
        
        if qType == QueueType.TYPE_BUILDING then
            local freeSpdT = GlobalData:call("shared"):getProperty("freeSpdT")
            if self.m_lastTime <= freeSpdT then 
                NightCityController:getInstance():trigger(NightCityEvents.HideBuildBtnView)
            end
        end

        self.accGoldBtn:setGoldText(self.m_gold)
    end
end

function NCFunBuildBtns:onCostGoldBack()
    local buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    if not buildInfo then return end

    local state = buildInfo:getProperty("state")
    if state == FUN_BUILD_NORMAL then
        if self.m_gold > 0 then
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
			if playerInfo:getProperty("gold") < self.m_gold then
                YesNoDialog:call('gotoPayTips')
                return
            end
        end

        QueueController:call("startCCDQueue", self.m_qid, "", false, self.m_gold, "", 1)
    else
        FunBuildController:call("costCD", self.m_buildingKey, "", self.m_gold)
    end
end

function NCFunBuildBtns:onClickGoldAcc()
    if self.m_gold > 0 then
        local function confirm() self:onCostGoldBack() end
        YesNoDialog:showTime(getLang("102283"), confirm, self.m_lastTime, getLang("104903"))
    else
        FunBuildController:call("costCD", self.m_buildingKey, "", self.m_gold)
    end

    NightCityController:getInstance():trigger(NightCityEvents.HideBuildBtnView)
end

function NCFunBuildBtns:getGuideNodeByKey(key)
    if self.guideBtns[key] then
        return self.guideBtns[key].m_btn1
    end
end
function NCFunBuildBtns:updateRedP(ref)
    if self:isVisible() and ref and ref:getCString() == self.m_buildingKey then
        for i,v in ipairs(self.btns) do
            v:updateRedP()
        end
    end
end
function NCFunBuildBtns:onEnter()
    self:onEnterFrame(0)
    registerScriptObserver(self, self.updateRedP, "NCFunBuildBtn_redP_refresh")
end

function NCFunBuildBtns:onExit()
    unregisterScriptObserver(self, "NCFunBuildBtn_redP_refresh")
end

----------------btn-----------------------
function NCFunBuildBtn:create(btnConfig)
    local btn = NCFunBuildBtn.new()
    CCBLoadFile('NCFunBuildBtn', btn)
    btn:initBtn(btnConfig)
    return btn
end

function NCFunBuildBtn:initBtn(btnConfig)
    self.m_btnConfig = btnConfig

    if btnConfig.key == "acc_gold" then
        self.m_icon1Node:removeAllChildren()
        self.m_spdNode:setVisible(true)
    else
        local icon = btnConfig.icon
        local text = btnConfig.text
        local callback = btnConfig.callback
        if icon and text and callback then
            -- 通用
            self.m_icon1Node:removeAllChildren()
            local icon = CCLoadSprite:createSprite(icon)
            icon:setTag(99)
            CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 96, false)
            self.m_icon1Node:addChild(icon)

            self.m_name2:setString(getLang(text))
        end
        -- 添加按钮动画
        if btnConfig.btnAni and btnConfig.btnAni ~= "" then
            local aniArr = string.split(btnConfig.btnAni,";")
            local aniType = aniArr[1]
            if aniType == "Particle" then
                self:addBtnParticle(self)
            elseif aniType == "Spine" then
                --"Spine;HolyLand_face;skinparticle/guideCircle;sk_guideCircle;0.5"
                local scaleNum = aniArr[5]
                self:addBtnSpine(self,aniArr[2],aniArr[3],aniArr[4],scaleNum)
            end
        end
    end
    self:updateRedP()
   
end
function NCFunBuildBtn:onButtonClick()
    -- 点击按钮
    if self.m_btnConfig.callback then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        self.m_btnConfig.callback(self.m_btnConfig)
    end
end

function NCFunBuildBtn:setGoldText(num)
    self.m_goldLabel:setString(CC_CMDITOA(num))
end
function NCFunBuildBtn:updateRedP()
        --刷新小红点
    if self.m_btnConfig.getRedCnt then
        local redCnt = self.m_btnConfig.getRedCnt()
        self.m_nodeRedP:setVisible(redCnt > 0)
    end
end

function NCFunBuildBtn:addBtnParticle(baseNode)
    for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			baseNode:addChild(particle)
		end
	end
end

function NCFunBuildBtn:addBtnSpine(baseNode,resName,jsonName,atlasName,scaleNum)
    CCLoadSprite:call("loadDynamicResourceByName", resName)
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath ..jsonName..".json"
    local _spineAtlas = _rootPath .. atlasName..".atlas"
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local animationObj = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if animationObj then
            local loopState = isLoop or true
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, "animation", loopState)
            if scaleNum then
                animationObj:setScale(scaleNum)
            end
            baseNode:addChild(animationObj)
            return animationObj
        end
    end
    return nil
end

return NCFunBuildBtns