--[[
    WorldCraftQuizBetView
    竞猜投注界面
]]

local WorldCraftQuizBetView = class("WorldCraftQuizBetView", PopupBaseView)

function WorldCraftQuizBetView:create(quizInfo)
    local view = WorldCraftQuizBetView.new()
    Drequire("game.worldCraft.match.WorldCraftQuizBetView_ui"):create(view)
    if view:initView(quizInfo) then return view end
end

function WorldCraftQuizBetView:ctor()
    self.quizCtrl = require("game.worldCraft.match.WorldCraftQuizController").getInstance()
end

function WorldCraftQuizBetView:initView(quizInfo)
    self.m_info = quizInfo
    self.m_maxNum = self.quizCtrl.coinCount
    self.ui.m_coinCount:setString(getLang("45000750", tostring(self.quizCtrl.coinCount))) -- 45000750=我的天使币：{0}
    self.ui.m_teamName1:setString(self.m_info.team1.name)
    self.ui.m_teamName2:setString(self.m_info.team2.name)
    self:setBanner()
    self:initEditbox()
    return true
end

function WorldCraftQuizBetView:setBanner()
    local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(self.m_info.team1.banner)
    local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
    local sf = CCLoadSprite:call("loadResource", banner)
    if sf then
        self.ui.m_banner1:setSpriteFrame(sf)
    end

    newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(self.m_info.team2.banner)
    banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
    sf = CCLoadSprite:call("loadResource", banner)
    if sf then
        self.ui.m_banner2:setSpriteFrame(sf)
    end
end

function WorldCraftQuizBetView:initEditbox()
    local img = CCLoadSprite:call("createScale9Sprite", "BG_tanchukuang02.png")  
	img:setAnchorPoint(0.5, 0.5)
    self.m_editBox = cc.EditBox:create(self.ui.m_editRoot:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.ui.m_editRoot:getContentSize().width / 2,self.ui.m_editRoot:getContentSize().height / 2)
	self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBox:setFontSize(10)
	self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) 
    self.m_editBox:setPlaceHolder("")
    
    self.m_editLastTime = "0"
    local function editCB (strEventName,pSender)
        local minNum = 1
        if tostring(pSender) == "began" then
            -- do nothing
        elseif tostring(pSender) == "ended" then
            -- do nothing
        elseif tostring(pSender) == "return" then
            if self.m_editBox:getText() ~= nil then
                local num = atoi(self.m_editBox:getText())
                if num > self.m_maxNum then
                    self.m_editBox:setText(tostring(num))
                elseif num < minNum then
                    self.m_editBox:setText("1")
                end
            end
        elseif tostring(pSender) == "changed" then
            local text = self.m_editBox:getText()
            if string.len(text) > 0 and tonumber(text) == nil then
				self.m_editBox:setText(self.m_editLastTime)
            end
            self.m_editLastTime = self.m_editBox:getText()
            local num = atoi(self.m_editBox:getText())
            if num > self.m_maxNum then
                self.m_editBox:setText(tostring(num))
            end
        end
    end

    self.m_editBox:registerScriptEditBoxHandler(editCB)
    self.ui.m_editRoot:addChild(self.m_editBox)
end

function WorldCraftQuizBetView:onEnter()

end

function WorldCraftQuizBetView:onExit()

end

function WorldCraftQuizBetView:onSelectTeam1()
    if self.m_selTeam ~= self.m_info.team1.uuid then
        self.m_selTeam = self.m_info.team1.uuid
        self.ui.m_selBg1:setVisible(true)
        self.ui.m_selBg2:setVisible(false)
    end
end

function WorldCraftQuizBetView:onSelectTeam2()
    if self.m_selTeam ~= self.m_info.team2.uuid then
        self.m_selTeam = self.m_info.team2.uuid
        self.ui.m_selBg1:setVisible(false)
        self.ui.m_selBg2:setVisible(true)
    end
end

function WorldCraftQuizBetView:onClickBetButton()
    if not self.m_selTeam or self.m_selTeam == "" then
        -- 45000756=请点击你认为可以获胜的小队进行选择
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000756"))
        return
    end

    local coinCount = atoi(self.m_editBox:getText())
    if coinCount < 1 or coinCount > self.quizCtrl.coinCount then
        return
    end

    self:onCloseButtonClick()
    self.quizCtrl:quizBetting(self.m_selTeam, coinCount)
end

function WorldCraftQuizBetView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return WorldCraftQuizBetView