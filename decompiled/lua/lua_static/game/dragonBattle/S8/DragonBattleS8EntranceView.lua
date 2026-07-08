-- s8巨龙入口界面
local DragonBattleS8EntranceView = class("DragonBattleS8EntranceView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS8EntranceView.__index = DragonBattleS8EntranceView

function DragonBattleS8EntranceView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
    local view = DragonBattleS8EntranceView.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8EntranceView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function DragonBattleS8EntranceView:initView()
    CCLoadSprite:doResourceByCommonIndex(205, true)
    self:addBPView()
    self.mainGroup = 1
    self.mainMaxGroup = 1
    self:initMain()
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_nodeProcess:setPositionY(self.ui.m_nodeProcess:getPositionY() - Cocos_iPhoneXBottomSpace*2) 
	end
	
	return true
end

function DragonBattleS8EntranceView:addBPView()
    CCLoadSprite:call("loadDynamicResourceByName", "57581_face")
    local bpCtl = require("game.WelfareIntegrate.DragonBP.DragonBPController").getInstance()
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    local sprBP = CCLoadSprite:call("createSprite","integrateDragonBP.png")
    local btnSize = self.ui.m_btnBP:getContentSize()
    sprBP:setPosition(ccp(btnSize.width/2,btnSize.height/2))
    self.ui.m_btnBP:addChild(sprBP)
    self.ui.m_btnBP:setVisible(bpCtl:checkIsOpen())
end

function DragonBattleS8EntranceView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function DragonBattleS8EntranceView:onTipBtnClick()
	LuaController:call("showFAQ", "45216")
end

function DragonBattleS8EntranceView:onClickBP()
	self.dbs8Ctrl:gotoDragonBPView()
end

function DragonBattleS8EntranceView:onBtnInfo()
	local params = {}
	params.title = getLang("681820")
	params.info = getLang("10200384") 
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function DragonBattleS8EntranceView:onControlClickS8Field()
    local minDays = self.dbs8Ctrl:getS8EnterMinDays()
    local now = GlobalData:call("getTimeStamp")
    local gap = now - GlobalData:call("shared"):getProperty("serverOpenTimeForUser")
    gap = gap / SEC_OF_DAY 
    if gap >= minDays then
        if CCCommonUtilsForLua:isFunOpenByKey("dragon_joinnew_s11") then
            local view = Drequire("game.dragonBattle.S11.DragonBattleJoinViewLua"):create()
            PopupViewController:addPopupInView(view)
        else
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("DragonBattleJoinView"), "name")
            LuaController:call("openPopViewInLua", dict)
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52139115", minDays))
    end
end

function DragonBattleS8EntranceView:onControlClickS8Shop()
    if CCCommonUtilsForLua:isFunOpenByKey("dragon_shop_s8") then
        local view = Drequire("game.dragonBattle.S8.shop.DragonBattleS8ShopView"):create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

function DragonBattleS8EntranceView:onControlClickS8Guess()
    if CCCommonUtilsForLua:isFunOpenByKey("gamble_dragon_battle") then
        local view = Drequire("game.CommonPopup.QuizBet.view.QuizBetMainView"):create()
        if view then
            PopupViewController:addPopupInView(view)
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

function DragonBattleS8EntranceView:getNowTime()
    return getTimeStamp()
end

function DragonBattleS8EntranceView:refreshConfig()
    if not self.xmlData then
        self.xmlData = CCCommonUtilsForLua:getGroupByKey("wa_schedules8")
    end

    local dataCnt = table.countKey(self.xmlData,function ( cur )
		return atoi(cur.tab) == self.mainGroup
    end)
   
    local count = 0
    self.groupMap = {}
    local now = self:getNowTime()
    self.lastTitle = {}
    for _, data in ipairs4ScatteredT(self.xmlData) do
        self.mainMaxGroup = math.max(atoi(data.tab), self.mainMaxGroup)
        if atoi(data.tab) == self.mainGroup then
            local endTime = atoi(data.timeStamp)
            if now < endTime then
                if self.group == -1 then
                    if count > 0 then
                        self.group = atoi(data.group)
                    else
                        self.group = 0
                    end
    
                    self.endTime = endTime
                end
            end
    
            self.groupMap[data.group] = self.groupMap[data.group] or {}
            table.insert(self.groupMap[data.group], data)
    
            count = count + 1
    
            if count == dataCnt then
                self.lastTitle = splitString(data.title, ";")
    
                if self.group == -1 then
                    self.group = atoi(data.group)
                    self.endTime = -1
                end
            end
    
            if atoi(data.group) > self.maxGroup then
                self.maxGroup = atoi(data.group)
            end
        end
    end
end

function DragonBattleS8EntranceView:refreshView()
    if self.group == 0 then
        self.ui.m_openNode:setVisible(false)
        self.ui.m_unOpenNode:setVisible(true)
        self:initUnOpenNode()
    else
        self.ui.m_openNode:setVisible(true)
        self.ui.m_unOpenNode:setVisible(false)
        self:initOpenNode()
        self:refreshBtn()
    end
end

function DragonBattleS8EntranceView:refreshStage()
    self:refreshConfig()
    self:refreshView()
    self:refreshMainBtn()
end

function DragonBattleS8EntranceView:initUnOpenNode()
    local k4 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k4")
    local k5 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k5")
    local k6 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k6")
    self.k7 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k7")

    self.ui.m_uText1:setString(getLang(k4))
    self.ui.m_uText2:setString(getLang(k5))
    self.ui.m_uText3:setString(getLang(k6))
end

function DragonBattleS8EntranceView:initOpenNode()
    self.ui.m_barNode:removeAllChildren()
    self.ui.m_proNode:removeAllChildren()
    self.ui.m_textNode:removeAllChildren()

    local data = self.groupMap[tostring(self.group)] or {}
    local max = table.getn(data)

    local getEndTime = false
    for k, v in ipairs(data) do
        if self:getNowTime() < atoi(v.timeStamp) and not getEndTime then
            getEndTime = true
            self.endTime = atoi(v.timeStamp)
        end
    end

    local now = 0
    if self.endTime > 0 then
        for index, nInfo in ipairs(data) do
            if atoi(nInfo.timeStamp) == self.endTime then
                now = index

                local titles = splitString(nInfo.title, ";")
                
                if titles[1] then
                    self.ui.m_text1:setString(getLang(titles[1]))
                else
                    self.ui.m_text1:setString("")
                end
                
                if titles[2] then
                    self.ui.m_text2:setString(getLang(titles[2]))
                else
                    self.ui.m_text2:setString("")
                end
                break
            end
        end

        if self.endTime > atoi(data[max].timeStamp) then now = max + 1 end
    else
        now = max + 1
    end

    local size = self.ui.m_proBg:getContentSize()
    local dis = size.width / (max - 1)

    local originX = 0
    local disExt = 0
	for index = 1, max do

		local dotBg = CCLoadSprite:call("createScale9Sprite", "line_white.png")
		dotBg:setContentSize(cc.size(2, size.height - 2))
        CCCommonUtilsForLua:setSpriteGray(dotBg, true)
		dotBg:setPositionX(originX)
		self.ui.m_proNode:addChild(dotBg)

        local textNode = cc.Node:create()
        textNode:setPositionX(originX)
        self.ui.m_textNode:addChild(textNode)
        self:initText(textNode, data[index], dis - 5 )

        if index < now-1 and index ~= max then
            local pro = CCLoadSprite:call("createScale9Sprite", "PRO_lvse.png")
            pro:setAnchorPoint(ccp(0, 0.5))
            pro:setContentSize(cc.size(dis, size.height - 5))
            pro:setPositionX(originX)
            self.ui.m_barNode:addChild(pro)
        elseif now-1 == index and data[index+1] then
            local timeBegin = data[index].timeStamp
            local timeEnd = data[index+1].timeStamp
            local nowTime = self:getNowTime()
            disExt = dis * (nowTime - timeBegin) / (timeEnd - timeBegin)
            local proExt = CCLoadSprite:call("createScale9Sprite", "PRO_lvse.png")
            proExt:setAnchorPoint(ccp(0, 0.5))
            proExt:setContentSize(cc.size(disExt, size.height - 5))
            proExt:setPositionX(originX)
            self.ui.m_barNode:addChild(proExt)
        end

        if index < now or now > max then
			local dot = CCLoadSprite:call("createSprite", "PRO_diban01.png")
            dot:setPositionX(originX)
			self.ui.m_proNode:addChild(dot)
        end

        if index == now-1 and data[index+1] then
			self:addParticle(originX+disExt)
        end

        originX = originX + dis
    end
end

function DragonBattleS8EntranceView:addParticle( originX)
	local prefix = "Feedback_"
	local count = 4
	for i = 2, count do
		local particle = ParticleController:call("createParticle", prefix .. i)
		particle:setPositionType(1)
		particle:setContentSize(cc.size(1000, 1000))
		particle:setPositionX(originX)
		self.ui.m_proNode:addChild(particle)
	end
end

function DragonBattleS8EntranceView:refreshBtn()
    if self.group == 1 and self.group == self.maxGroup then
        self.ui.m_leftBtn:setVisible(false)
        self.ui.m_rightBtn:setVisible(false)
    elseif self.group == 1 then
        self.ui.m_leftBtn:setVisible(false)
        self.ui.m_rightBtn:setVisible(true)
    elseif self.group == self.maxGroup then
        self.ui.m_leftBtn:setVisible(true)
        self.ui.m_rightBtn:setVisible(false)
    else
        self.ui.m_leftBtn:setVisible(true)
        self.ui.m_rightBtn:setVisible(true)
    end
end

function DragonBattleS8EntranceView:initText(node, data, dis)
    local originY = 40 
    local date = os.date("!%m-%d", atoi(data.timeStamp)+86400)
    local text = cc.Label:createWithSystemFont(date, "Helvetica", 16, cc.size(dis, 0))
    text:setColor(cc.c3b(255, 255, 255))
    text:setAnchorPoint(ccp(0.5, 1))
    text:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    text:setPositionY(originY)
    node:addChild(text)
    originY = originY - 60

    local titles = splitString(data.title, ";")

    if titles[1] then
        local text1 = cc.Label:createWithSystemFont(getLang(titles[1]), "Helvetica", 16, cc.size(dis, 0))
        text1:setColor(cc.c3b(236, 220, 170))
        text1:setAnchorPoint(ccp(0.5, 1))
        text1:setPositionY(originY)
        text1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        -- node:addChild(text1)
        -- originY = originY - text1:getContentSize().height
    end
    
    if titles[2] then
        local text2 = cc.Label:createWithSystemFont(getLang(titles[2]), "Helvetica", 16, cc.size(dis, 0))
        text2:setColor(cc.c3b(236, 220, 170))
        text2:setAnchorPoint(ccp(0.5, 1))
        text2:setPositionY(originY)
        text2:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        node:addChild(text2)
        originY = originY - text2:getContentSize().height
    end
end

function DragonBattleS8EntranceView:onEnterFrame()
    local now = self:getNowTime()
    if self.endTime > 0 then
        local remain = self.endTime - now
        if self.group == 0 then
            self.ui.m_uText4:setString(getLang(self.k7, format_time(remain)))
        else
            self.ui.m_text4:setString(format_time(remain))
        end

        if remain < 0 then self:refreshStage() end
    else
        if self.lastTitle[1] then
            self.ui.m_text1:setString(getLang(self.lastTitle[1]))
        end

        if self.lastTitle[2] then
            self.ui.m_text2:setString(getLang(self.lastTitle[2]))
        end

        self.ui.m_text4:setString(getLang("660802"))
    end
end

function DragonBattleS8EntranceView:onEnter()
	UIComponent:call("showPopupView", 1)
    self:onEnterFrame(0)
    local function update(dt) self:onEnterFrame(dt) end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
end

function DragonBattleS8EntranceView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function DragonBattleS8EntranceView:onClickLeft()
    self.group = self.group - 1
    self:refreshView()
    self:refreshBtn()
end

function DragonBattleS8EntranceView:onClickRight()
    self.group = self.group + 1
    self:refreshView()
    self:refreshBtn()
end

function DragonBattleS8EntranceView:onClickMainLeft()
	self.mainGroup = self.mainGroup - 1
    self:initMain()
end

function DragonBattleS8EntranceView:onClickMainRight()
    self.mainGroup = self.mainGroup + 1
    self:initMain()
end

function DragonBattleS8EntranceView:initMain()
    self.group = -1
    self.maxGroup = 0
    self.endTime = 0
    self.finalDialog = {}
    self.groupMap = {}
    self:refreshStage()
end

function DragonBattleS8EntranceView:refreshMainBtn()
    if self.mainGroup == 1 and self.mainGroup == self.mainMaxGroup then
        self.ui.m_mainLeftBtn:setVisible(false)
        self.ui.m_mainRightBtn:setVisible(false)
    elseif self.mainGroup == 1 then
        self.ui.m_mainLeftBtn:setVisible(false)
        self.ui.m_mainRightBtn:setVisible(true)
    elseif self.mainGroup == self.mainMaxGroup then
        self.ui.m_mainLeftBtn:setVisible(true)
        self.ui.m_mainRightBtn:setVisible(false)
    else
        self.ui.m_mainLeftBtn:setVisible(true)
        self.ui.m_mainRightBtn:setVisible(true)
    end
end

return DragonBattleS8EntranceView
