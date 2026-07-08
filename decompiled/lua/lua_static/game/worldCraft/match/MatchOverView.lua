local MatchOverView = class("MatchOverView", PopupBaseView)

function MatchOverView:ctor()
    Drequire("game.worldCraft.match.MatchOverView_ui"):create(self, 1)
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
    self.group = -1
    self.maxGroup = 0
    self.endTime = 0
    self.finalDialog = {}
    self.groupMap = {}
    self:refreshStage()
end

function MatchOverView:refreshConfig()
    if not self.xmlData then
        self.xmlData = CCCommonUtilsForLua:getGroupByKey("wcb_schedule")
    end

    local dataCnt = sizen(self.xmlData)

    local count = 0
    self.groupMap = {}
    local now = getTimeStamp()
    for _, data in ipairs4ScatteredT(self.xmlData) do
        local endTime = atoi(data.timeStamp) + atoi(data.duration)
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

function MatchOverView:refreshView()
    if self.group == 0 then
        self.ui.m_openNode:setVisible(false)
        self.ui.m_unOpenNode:setVisible(true)
        self:initUnOpenNode()
    else
        -- self.ui.m_openNode:setVisible(true)
        self.ui.m_openLayer:setVisible(true)
        self.ui.m_unOpenNode:setVisible(false)
        self:initOpenNode()
        self:refreshBtn()
    end
end

function MatchOverView:refreshStage()
    self:refreshConfig()
    self:refreshView()
end

function MatchOverView:initUnOpenNode()
    local k7 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldCraft", "k7")
    local k8 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldCraft", "k8")
    local k9 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldCraft", "k9")
    self.k10 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldCraft", "k10")

    self.ui.m_uText1:setString(getLang(k7))
    self.ui.m_uText2:setString(getLang(k8))
    self.ui.m_uText3:setString(getLang(k9))
    self.ui.m_infoBtn:setVisible(false)
    self.ui.m_dispatchBtn:setVisible(false)
end

function MatchOverView:initOpenNode()
    self.ui.m_infoBtn:setVisible(true)
    self.ui.m_dispatchBtn:setVisible(false)
    
    self.ui.m_barNode:removeAllChildren()
    self.ui.m_proNode:removeAllChildren()
    self.ui.m_textNode:removeAllChildren()
    self.ui.m_enterBtn:setPositionX(180)

    if self.endTime == -1 then
        if self.ctrl.dispatch then
            self.ui.m_enterBtn:setPositionX(0)
            self.ui.m_dispatchBtn:setVisible(true)
        else
            self.ui.m_enterBtn:setPositionX(180)
        end
    end

    local data = self.groupMap[tostring(self.group)]
    local max = table.getn(data)

    local now = 0
    if self.endTime > 0 then
        for index, nInfo in ipairs(data) do
            if atoi(nInfo.timeStamp) + atoi(nInfo.duration) == self.endTime then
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

                local x = self.ui.m_text1:getPositionX()
                local size = self.ui.m_text1:getContentSize()
                self.ui.m_relateBtn:setPositionX(x + size.width / 2 + 38)

                break
            end
        end

        if self.endTime > atoi(data[max].timeStamp) + atoi(data[max].duration) then now = max + 1 end
    else
        now = max + 1
    end

    local size = self.ui.m_proBg:getContentSize()
    local dis = size.width / (max - 1)

    local originX = 0
    for index = 1, max do
        local dotBg = CCLoadSprite:call("createScale9Sprite", "line_white.png")
		dotBg:setContentSize(cc.size(2, size.height - 2))
        CCCommonUtilsForLua:setSpriteGray(dotBg, true)
        dotBg:setPositionX(originX)
        self.ui.m_proNode:addChild(dotBg)

        local textNode = cc.Node:create()
        textNode:setPositionX(originX)
        self.ui.m_textNode:addChild(textNode)
        self:initText(textNode, data[index], dis - 5)

        if index < now and index ~= max then
            local pro = CCLoadSprite:call("createScale9Sprite", "PRO_lvse.png")
            pro:setAnchorPoint(ccp(0, 0.5))
            pro:setContentSize(cc.size(dis, size.height - 2))
            pro:setPositionX(originX)
            self.ui.m_barNode:addChild(pro)
        end

        if index < now or now > max then
            local dot = CCLoadSprite:call("createSprite", "PRO_diban01.png")
            dot:setPositionX(originX)
            self.ui.m_proNode:addChild(dot)
        end

        if index == now then
            self:addParticle(originX)
            -- local dot = CCLoadSprite:call("createSprite", "PRO_diban01.png")
            -- dot:setPositionX(originX)
            -- self.ui.m_proNode:addChild(dot)

            -- local fadeIn = cc.FadeIn:create(1)
            -- local fadeOut = cc.FadeOut:create(1)
            -- local seq = cc.Sequence:create(fadeIn, fadeOut)
            -- local forever = cc.RepeatForever:create(seq)
            -- dot:runAction(forever)
        end

        originX = originX + dis
    end
end

function MatchOverView:addParticle( originX)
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

function MatchOverView:refreshBtn()
    if self.group == 1 then
        self.ui.m_leftBtn:setVisible(false)
        self.ui.m_rightBtn:setVisible(true)
        if self.group == self.maxGroup then
            self.ui.m_rightBtn:setVisible(false)
        end
    elseif self.group == self.maxGroup then
        self.ui.m_leftBtn:setVisible(true)
        self.ui.m_rightBtn:setVisible(false)
    else
        self.ui.m_leftBtn:setVisible(true)
        self.ui.m_rightBtn:setVisible(true)
    end
end

function MatchOverView:initText(node, data, dis)
    local originY = 40 

    local date = os.date("!%m.%d", atoi(data.timeStamp)) 
    local text = cc.Label:createWithSystemFont(date, "Helvetica", 16, cc.size(dis, 0))
    text:setColor(cc.c3b(255, 255, 255))
    text:setAnchorPoint(ccp(0.5, 1))
    text:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    text:setPositionY(originY)
    node:addChild(text)
    -- originY = originY - text:getContentSize().height
    originY = originY - 60

    local titles = splitString(data.title, ";")

    if titles[1] then
        local text1 = cc.Label:createWithSystemFont(getLang(titles[1]), "Helvetica", 16, cc.size(dis, 0))
        text1:setColor(cc.c3b(237, 227, 63))
        text1:setAnchorPoint(ccp(0.5, 1))
        text1:setPositionY(originY)
        text1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        node:addChild(text1)
        originY = originY - text1:getContentSize().height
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

function MatchOverView:onEnterFrame()
    local now = getTimeStamp()

    if self.endTime > 0 then
        local remain = self.endTime - now
        if self.group == 0 then
            self.ui.m_uText4:setString(getLang(self.k10, format_time(remain)))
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

function MatchOverView:onEnter()
    self:onEnterFrame(0)
    local function update(dt) self:onEnterFrame(dt) end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
end

function MatchOverView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function MatchOverView:onClickInfo()
    require("game.worldCraft.match.MatchController").getInstance():reqBaseData(true)
end

function MatchOverView:onClickRank()
    -- local view = Drequire("game.worldCraft.match.FinalRankView").new()
    -- 世界榜
    local view = Drequire("game.worldCraft.match.WorldCraftRankView"):create()
    PopupViewController:addPopupInView(view)
end

function MatchOverView:onClickDispatch()
    local view = Drequire("game.worldCraft.match.DispatchView").new()
    PopupViewController:addPopupInView(view)
end

function MatchOverView:onClickRule()
    self.ctrl:showRule()
end

function MatchOverView:onClickRwd()
    local view = Drequire("game.worldCraft.match.WorldCraftRewardView"):create()
    PopupViewController:addPopupInView(view)
end

function MatchOverView:onClickEvent()
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
end

function MatchOverView:onClickTip()
    FaqHelper:call("showSingleFAQ", "45314")
end

function MatchOverView:onClickLeft()
    self.group = self.group - 1
    self:refreshView()
    self:refreshBtn()
end

function MatchOverView:onClickRight()
    self.group = self.group + 1
    self:refreshView()
    self:refreshBtn()
end

function MatchOverView:onClickRelate()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52023015"))
    PopupViewController:call("addPopupView", view)
end

return MatchOverView