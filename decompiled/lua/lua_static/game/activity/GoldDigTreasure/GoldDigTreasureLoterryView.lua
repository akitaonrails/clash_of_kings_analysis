-- @Author:fenghaibin 
-- @Date: 2019-11-29
-- @Description: 黄金探宝-黄金探宝tab
local GoldDigTreasureLoterryView = class("GoldDigTreasureLoterryView", function() return cc.Layer:create() end)
local stoneId = 36002065
local loterryNum1 = 1
local loterryNum2 = 10
local MAXLEVEL = 5
HoePic = {
    "HoeWhite.png",
    "HoeGreen.png",
    "HoeBlue.png",
    "HoeOrange.png",
    "HoeGold.png",
}
function GoldDigTreasureLoterryView:create(data)
    local view = GoldDigTreasureLoterryView.new()
    Drequire("game.activity.GoldDigTreasure.GoldDigTreasureLoterryView_ui"):create(view, 0)
    view.ctl = require("game.activity.GoldDigTreasure.GoldDigTreasureController").getInstance()
    if view:initView(data) then 
        return view 
    end
end

function GoldDigTreasureLoterryView:initView(data)
    self.m_data = data
    self:initParticle()

    self.ui.m_LvUpNode:setVisible(false)
    self.ui.m_pNodePre:setVisible(false)
    self.ui.m_upHoeNode:setSwallowsTouches(true)

    self.nowHoeLevel = math.tonumber(self.m_data.level) + 1
    local curHoe = HoePic[self.nowHoeLevel]
    if curHoe then
        self.ui.m_curHoe:setSpriteFrame(CCLoadSprite:call("loadResource", curHoe))
    end
    self.ui.m_lvLabel:setString(getLang("194002", self.nowHoeLevel))
    self.ui.m_previewLabel:setString(getLang("350405"))
    if self.nowHoeLevel < MAXLEVEL then
        self.ui.m_levelUpPerLabel:setString(getLang("9461200", self.m_data.levelUpPer) .. "%")
    else
        self.ui.m_levelUpPerLabel:setVisible(false)
        self.ui.m_HoeLvUpButton:setEnabled(false)
        self.ui.m_HoeMaxButton:setVisible(true)
    end
    self.ui.m_lv1Label:setString(getLang("194002", 1))
    self.ui.m_lv2Label:setString(getLang("194002", 2))
    self.ui.m_lv3Label:setString(getLang("194002", 3))
    self.ui.m_lv4Label:setString(getLang("194002", 4))
    self.ui.m_lv5Label:setString(getLang("194002", 5))
    self.ui.m_timeNode:setVisible(false)

    local levelData = self.m_data.levelConfigArray[self.nowHoeLevel]
    if levelData then 
        self.lotteryPrice = tonumber(levelData.lotteryPrice)
        self.ui.m_lvUpNumLabel:setString("x"..levelData.levelUpPrice)
        self.ui.m_lotteryCostNum1:setString("x"..levelData.lotteryPrice)
        local lotteryPrice2 = tostring(tonumber(levelData.lotteryPrice) * loterryNum2 / loterryNum1)
        self.ui.m_lotteryCostNum2:setString("x"..lotteryPrice2)
    end

    self.ui.m_hoeDesLabel:setString(getLang("9461195"))
    self.ui.m_resetHoeDes:setString(getLang("9461198"))
    self.ui.m_btnLotOneLabel:setString(getLang("9461197", loterryNum1))
    self.ui.m_btnLotTenLabel:setString(getLang("9461197", loterryNum2))

    self:initRwdNode()
    self:refreshView()

    return true
end

function GoldDigTreasureLoterryView:initParticle( )
    local particle = ParticleController:call("createParticle", "ShengWangTa_1")
    if particle then
        self.ui.m_particle:removeAllChildren()
        self.ui.m_particle:addChild(particle)
    end

    self.ui.m_animLevelHoe:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. "skinparticle/GoldDigTreasure_face.json"
    local atlas = rootPath .. "sk_GoldDigTreasure_face.atlas"
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
        self.animLevelUp = IFSkeletonAnimation:call("create", json, atlas)
        if self.animLevelUp then
            self.animLevelUp:setAnimation(0, "animation", true)
            self.ui.m_animLevelHoe:addChild(self.animLevelUp)
        end
    end
end

function GoldDigTreasureLoterryView:initRwdNode()
    local selectEvent = utils.getEventClass():new()
    selectEvent:add(self.refreshSelect,self)
    self.m_selectEvent = selectEvent

    local function selectCb(idx)
        return self.selectIdx == tonumber(idx)
    end

    self.rwdNodeTbl = {}
    for idx = 1, 5 do
        local nodeName = "m_rwdNode" .. tostring(idx)
        local params = {
            selectEvent = selectEvent,
            levelData = self.m_data.levelConfigArray[idx],
            idx = idx,
            nowHoeLevel = self.nowHoeLevel,
            selectCb = selectCb,
            ctl = self.ctl,
        }
        local rwdNode = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureLotteryNode"):create(params)
        self.ui[nodeName]:addChild(rwdNode)
        table.insert(self.rwdNodeTbl, rwdNode)
    end
end

function GoldDigTreasureLoterryView:refreshSelect(tbl)
    self.selectIdx = tonumber(tbl.index)
end

function GoldDigTreasureLoterryView:refreshRwdNode()
    if table.isNilOrEmpty(self.rwdNodeTbl) then
        return
    end
    for _,node in ipairs(self.rwdNodeTbl) do
        node:refreshNode(self.nowHoeLevel)
    end
    for idx = 1, 5 do    
        local bgName = "m_bgLevelHoe" .. tostring(idx)
        local sf = CCLoadSprite:call("getSF", "circleBG.png")
        if idx == self.nowHoeLevel then
            local nodeName = "m_sprLevelHoe" .. tostring(idx)
            if self.animLevelUp then
                self.animLevelUp:setPosition(self.ui[nodeName]:getPosition())
            end
            sf = CCLoadSprite:call("getSF", "BG_tubiaokuang01.png")
            self.ui[bgName]:setScale(0.7) 
        else
            self.ui[bgName]:setScale(1)
        end
        if sf then
            self.ui[bgName]:setSpriteFrame(sf) 
        end
    end
end

function GoldDigTreasureLoterryView:refreshView()
    local levelUpData = self.ctl:getLevelUpData()
    local toolInfo = ToolController:call("getToolInfoForLua", stoneId)
    if toolInfo then
        self.count = toolInfo:call("getCNT")
        self.ui.m_stoneNumLabel:setString(getLang("9461196", self.count))
    end

    -- if not levelUpData then return end
    if levelUpData then
        if levelUpData.levelUpSuccessFlag == "1" then
            self.nowHoeLevel = math.tonumber(levelUpData.level) + 1
            local curHoe = HoePic[self.nowHoeLevel]
            if curHoe then
                self.ui.m_curHoe:setSpriteFrame(CCLoadSprite:call("loadResource", curHoe))
            end
            self.ui.m_lvLabel:setString(getLang("194002", self.nowHoeLevel))
            if self.nowHoeLevel < MAXLEVEL then
                self.ui.m_levelUpPerLabel:setString(getLang("9461200", levelUpData.levelUpPer) .. "%")
            else
                self.ui.m_levelUpPerLabel:setVisible(false)
                self.ui.m_HoeLvUpButton:setEnabled(false)
                self.ui.m_HoeMaxButton:setVisible(true)
            end
            local levelData = self.m_data.levelConfigArray[self.nowHoeLevel]
            if levelData then 
                self.lotteryPrice = tonumber(levelData.lotteryPrice)
                self.ui.m_lvUpNumLabel:setString("x"..levelData.levelUpPrice)
                self.ui.m_lotteryCostNum1:setString("x"..levelData.lotteryPrice)
                local lotteryPrice2 = tostring(tonumber(levelData.lotteryPrice) * loterryNum2 / loterryNum1)
                self.ui.m_lotteryCostNum2:setString("x"..lotteryPrice2)
            end
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("5600237"))
        else
            self.ui.m_levelUpPerLabel:setString(getLang("9461200", levelUpData.levelUpPer) .. "%")
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("5600238"))
        end
        self.ctl:resetLevelUpData()
    end

    self:refreshRwdNode()
end

function GoldDigTreasureLoterryView:showLevelUpAnim()
    if self.animationObj then
        self.playAnimation = true
        self.animationObj:setAnimation(0, "animation", false)
    end
end

function GoldDigTreasureLoterryView:onEnter()
    registerScriptObserver(self, self.refreshView, "GoldDigTreasureLottery_refresh")
    self.ctl.m_levelUpEvent:add(self.showLevelUpAnim, self)
end

function GoldDigTreasureLoterryView:onExit()
    unregisterScriptObserver(self, "GoldDigTreasureLottery_refresh")
    self.ctl.m_levelUpEvent:remove(self.showLevelUpAnim, self)
end

function GoldDigTreasureLoterryView:onCleanup( )
    self.m_selectEvent:remove(self.refreshSelect,self)
end

function GoldDigTreasureLoterryView:onLotteryBtn1( )
    if self.count < self.lotteryPrice then 
        LuaController:flyHint("", "", getLang("9461223"))
        return
    end
    self.ctl:reqLottery(loterryNum1)
end

function GoldDigTreasureLoterryView:onLotteryBtn2( )
    local lotteryPriceMore = self.lotteryPrice * loterryNum2 / loterryNum1
    if self.count < lotteryPriceMore then 
        LuaController:flyHint("", "", getLang("9461223"))
        return
    end
    self.ctl:reqLottery(loterryNum2)
end

function GoldDigTreasureLoterryView:onHoeLvUpClick( )
    local saveTime = cc.UserDefault:getInstance():getStringForKey("GOLDDIGTREASURE_DRAW_TIPS_SHOW", "")
    if saveTime ~= "" then
        saveTime = tonumber(saveTime)
        local curTime = getTimeStamp()
        if curTime < saveTime then
            self.ctl:reqLevelUp()
            return
        end
    end

    local function callback()
        self.ctl:reqLevelUp()
    end 
    local params = {strTip = getLang("9461202"), 
                    strCheckIsNotShowToday = "GOLDDIGTREASURE_DRAW_TIPS_SHOW",
                    onOkChkCallback = callback}
    local view = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureConfirm"):create(params)
    PopupViewController:addPopupView(view)

end

function GoldDigTreasureLoterryView:onBtnLvUpClose( )
    self.ui.m_LotteryBtn1:setEnabled(true)
    self.ui.m_LotteryBtn2:setEnabled(true)
    self.ui.m_LvUpNode:setVisible(false)
end

function GoldDigTreasureLoterryView:onBtnOpenLvUp( )
    self.ui.m_LotteryBtn1:setEnabled(false)
    self.ui.m_LotteryBtn2:setEnabled(false)
    self.ui.m_LvUpNode:setVisible(true)
end

function GoldDigTreasureLoterryView:onClickRewardPreview( )
    local view = Drequire("game.activity.GoldDigTreasure.GoldDigTreasurePreview"):create(self.m_data)
    PopupViewController:addPopupView(view)
end

function GoldDigTreasureLoterryView:prepareData()
    if table.isNilOrEmpty(self.rwdDataTbl) then
        self.rwdDataTbl = {}
        for idx = 1, MAXLEVEL do
            local params = {}
            local levelData = self.m_data.levelConfigArray[idx]
            params.title = getLang('9461476', levelData.level + 1, levelData.circle)
            local reward = self.ctl:getRewards(levelData.lotteryReward)
            params.rwdData = reward.data
            table.insert(self.rwdDataTbl, params)
        end
    end
end

function GoldDigTreasureLoterryView:onClickBtnInfo()
    self:prepareData()
    local viewClass = Drequire("game.CommonPopup.commonMultiLevelRate.commonMultiLevelRateView")
    local view = viewClass:create(self.rwdDataTbl)
    PopupViewController:addPopupView(view)
end

return GoldDigTreasureLoterryView