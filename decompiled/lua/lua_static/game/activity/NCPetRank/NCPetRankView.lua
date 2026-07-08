-- @Author:fenghaibin 
-- @Date: 2021-09-03
-- @Description: 魔宠排行榜 主页面

local NCPetRankView = class("NCPetRankView", PopupBaseView)

function NCPetRankView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"NCPetRankView.ccbi",0,nil,true,
    {'onClickGo','onClickRankLocal','onClickBtnFaq'})
	self:initView()
end

function NCPetRankView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "NightCity_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NightPet_face")
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self:getMgrIns():reqData()
    self:initStaticTxt()
    self.m_switchNames = { getLang('105815'), getLang('140459')}
    self:setSwitch()
    self:initPlayerInfo()

    LogController:sendBiEvent("OpenNCPetRank")
    local petId = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "para1")
    self:initPetNode(petId)
    return true
end

function NCPetRankView:initPlayerInfo()
    --头像设置
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic      = playerInfo:getProperty("pic")
	local info_picVer   = playerInfo:getProperty("picVer")
	local info_uid      = playerInfo:getProperty("uid")
    local info_picfraId = playerInfo:getProperty("picfraId")
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 90)
    self.ui.m_headNode:removeAllChildren()
    self.ui.m_headNode:addChild(headIcon)
end

function NCPetRankView:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = 640
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,70,bw},parKey="NCPetRankViewSwitch"},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
        self.m_touchGroup = touchGroup
        touchGroup:highLight(1)
	end
end

function NCPetRankView:toggleIdx( switchIdx )
	self.curSwitchIdx = switchIdx
    self.ui.m_topRoot:setVisible(switchIdx == 1)
    self.ui.m_midRoot:setVisible(switchIdx == 1)
    self.ui.m_bottomRoot:setVisible(switchIdx == 1)
    self.ui.m_rankNode:setVisible(switchIdx == 2)
end

function NCPetRankView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_lblRankAll, getLang("5602120") },
        {self.ui.m_skillDes, getLang("52237378") },-- 52237378=魔宠技能展示
        {self.ui.m_rwdDes, getLang("52237377") },-- 52237377=排行榜奖励展示
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
		{self.ui.m_faqBtn,"52145679"}, --52145679=活动规则说明
        {self.ui.m_goNightCityBtn,"52237379"}, --52237379=前往永夜城
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end
end

function NCPetRankView:refreshView(data)
    if table.isNilOrEmpty(data) then
        return
    end
    self:updateTimer()
    self:refreshBox()
    local process = self:getMgrIns():getCurDataMem('process')
    local score = self:getMgrIns():getCurDataMem('score')
    self.ui.m_curPoints:setString(getLang("52237381") .. ":" .. score)
    self.ui.m_totalPoints:setString(getLang("182090") .. ":" .. process)

    if not self.m_initRank then
        self.m_initRank = true
        local params = {
            name = "MagicPetActivitySyncRank",
            id = "35366048",
            viewSize = self.ui.m_rankNode:getContentSize(),
        }
        local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
        local rankView = CommonRankRealTimeView:create(params)
        if rankView then
            self.ui.m_rankNode:addChild(rankView)
            self.m_rankView = rankView
        end
    end
end

function NCPetRankView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.NCPetRank.NCPetRankMgr").getInstance()
    end
    return self.m_mgrIns
end

function NCPetRankView:onCleanup()
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function NCPetRankView:onEnter()
    local id = self:getMgrIns():getActId()
    local nameId = luaXmlController:getPropByIdGroup("activity_panel", id, "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "52237380"   --52237380=魔宠大赛
    end
    local rankEnd = self:getMgrIns():checkRankEndTime()
    local titleTxt = rankEnd and getLang("52237516") or getLang(nameId)
    self.ui.m_titleTxt:setString(titleTxt)
    UIComponent:call("showPopupView", 1)
end

function NCPetRankView:onExit()
end

function NCPetRankView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end

    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("105801") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_leftTime:setString(strTmp)
        else
            self.ui.m_leftTime:setString(getLang('52237518', format_time(last)))
        end
    end)
end

function NCPetRankView:onClickGo()
    LogController:sendBiEvent("NCPetRankGo")
    PopupViewController:call("removeAllPopupView")
    if NightCityController:getInstance():isOpen() then
        NightCityController:getInstance():gotoScene()
    end
end

function NCPetRankView:onClickRankLocal()
    if not self.m_rankView then
        return
    end
    local curRank = self.m_rankView.myRank
    self.m_rankView:onRewardButtonClick(curRank)
end

function NCPetRankView:refreshBox(  )
    local _precessData = self:getMgrIns():getProgressData()
    if _precessData and #(_precessData) > 0 then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 580)
        if _view then
            self.ui.m_boxNode:removeAllChildren()
            self.ui.m_boxNode:addChild(_view)
        end
    end
end

function NCPetRankView:initPetNode(petId)
    local control = NCPetController:getInstance()
    local petModel = control:getPetModel()
    local configModel = control:getConfigModel()
    local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')

    local baseConfig = configModel:getNightPetConfigById(petId)
    -- 宠物
    local aniNode = NCPetBaseInfo:getPetAnimation(baseConfig)
    self.ui.m_petNode:addChild(aniNode)
    self.ui.m_petName:setString(getLang(baseConfig.name))
    utils.attachBgToLabel(self.ui.m_petName)

    local petTemp = {
        baseConfig = baseConfig,
        level = 1,
    }
    local skillList = petModel:getPetSkillList(petTemp)
    -- local baseList = skillList.base
    local baseList = skillList[1]
    local skillNum = baseList and #baseList or 0
    local nodeSize = 120
    local startPos = - (skillNum - 1) / 2 * 120
    for k,v in ipairs(baseList) do
        local skillTemp = {
            groupId = v.groupId,
            level = 1,
        }
        local _node = Drequire('game.activity.NCPetRank.NCPetRankNode'):create(skillTemp)
        local nodePos = startPos + ( k - 1 ) * nodeSize
        _node:setPositionX(nodePos)
        self.ui.m_petSkillNode:addChild(_node)
    end
end

function NCPetRankView:onClickBtnFaq()
	local params = {}
    params.title = getLang("52145679")
    local scoreDesStr = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "para2")
    local scoreDesTbl = string.splitNSep(scoreDesStr, '|;')
    local scoreDesTemp = ''
    for _,v in ipairs(scoreDesTbl) do
        scoreDesTemp = table.concat({scoreDesTemp,getLang(v[1], v[2], v[3], v[4], v[5], v[6]),'\n'})
    end
    params.info = table.concat({getLang('52237382'),'\n',scoreDesTemp,getLang('52237383')})
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return NCPetRankView