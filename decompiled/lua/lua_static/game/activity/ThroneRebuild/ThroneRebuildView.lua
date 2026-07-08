-- @Author:fenghaibin 
-- @Date: 2022-06-17
-- @Description: 王座重建活动 主页面

local ThroneRebuildView = class("ThroneRebuildView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local MOVE_TIME = 0
local CELL_SIZE = 640
local CELL_NUM = 4
function ThroneRebuildView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", string.format("CarnivalSkin_face"))
    utils.getExtendClass("Template_ui"):create(self,"ThroneRebuildView.ccbi",0,nil,true,
    {"onClickBtnFaq","onClickDonate","onBtnLeft","onBtnRight","onClickSkin1","onClickSkin2","onClickSkin3"})
	self:initView()
end

function ThroneRebuildView:initView()
    self:initStaticTxt()
    -- 子页的父结点
	self.m_contentNodes = {self.ui.m_donateNode,self.ui.m_rankNode1,self.ui.m_rankNode2}
	-- 子页实例
	self.m_contentRoots = {}
    self.m_switchNames = { getLang('52247522')}
    if self:getMgrIns():isDonateEnd() then
        self.ui.m_desInfo:setString(getLang('52247527'))
        self.m_switchNames = { getLang('52247522'), getLang('140459'), getLang('140460')}
    end
    self:setSwitch()

    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self.ui.m_donateBtn:setEnabled(false)
    self:initTableView()
    self:updateTimer()

    self.m_rightMaxOffet = -(CELL_NUM - 1) * CELL_SIZE
    self.ui.m_skinBaseNode:setVisible(false)
    self.ui.m_donateBtn:setVisible(false)

    self:getMgrIns():reqData()
    return true
end

function ThroneRebuildView:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = 640
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,67,bw},fc_cfg={cc.c3b(236, 220, 170),22},parKey="ThroneRebuildViewSwitch"},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
        self.m_touchGroup = touchGroup
        touchGroup:highLight(1)
	end
end

function ThroneRebuildView:toggleIdx( switchIdx )
	self.curSwitchIdx = switchIdx
    for i,v in ipairs(self.m_contentNodes) do
		v:setVisible( i == switchIdx )
		local content = self.m_contentRoots[i]
	end
	self.ui.m_touchBtn:setVisible(switchIdx ~= 1)
    if switchIdx ~= 1 then
        local content_node = self.m_contentRoots[switchIdx]
        if not content_node then
            local rankIds = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "para1")
            if not string.isNilOrEmpty(rankIds) then
                local rankTbl = string.split(rankIds, ';')
                local rankIdx = switchIdx-1
                local params = {
                    name = "KingdomRebuildRank",
                    id = rankTbl[rankIdx],
                    viewSize = self.ui['m_rankNode'..rankIdx]:getContentSize(),
                    hideRefreshBtn = true,
                }
                local content_node = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView"):create(params)
                if content_node then
                    self.m_contentRoots[switchIdx] = content_node
                    self.m_contentNodes[switchIdx]:addChild(content_node)
                end
            end
        end
	end
end

function ThroneRebuildView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_desInfo,getLang('52247523')}
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
        {self.ui.m_donateBtn,getLang('115801')}
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end

function ThroneRebuildView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.ThroneRebuild.ThroneRebuildMgr").getInstance()
    end
    return self.m_mgrIns
end

function ThroneRebuildView:refreshView()
    local data = self:getMgrIns():getData()
    if table.isNilOrEmpty(data) then
        return
    end
    self.ui.m_skinBaseNode:setVisible(true)
    self.ui.m_donateBtn:setVisible(true)
    self:refreshBox()
    local score = atoi(self:getMgrIns():getCurDataMem('score'))
    self.ui.m_curPoints:setString(getLang("52247526") .. ":" .. CC_ITOA_2K(score))
    local kingScore = atoi(self:getMgrIns():getCurDataMem('kingScore'))
    self.ui.m_curKingdomPoints:setString(getLang("138008", CC_ITOA_2K(kingScore)))
    if not table.isNilOrEmpty(self.m_KingPrecessData) and not table.isNilOrEmpty(self.m_kingProNodeTbl) then
        local maxData = self.m_KingPrecessData[#self.m_KingPrecessData]
        if atoi(maxData.target) < atoi(kingScore) then
            local lastNode = self.m_kingProNodeTbl[#self.m_kingProNodeTbl]
            lastNode.m_bar:setScaleX(1.15)
        end
    end

    self:setTableViewDataSource("m_contentTable", {1,2,3,4})
    local offset = self.ui.m_contentTable:getContentOffset()
    self:setArrowShow(offset.x)
end

function ThroneRebuildView:onCleanup()
end

function ThroneRebuildView:onEnter()
    local nameId = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "52247521"
    end
    self.ui.m_titleTxt:setString(getLang(nameId))
    UIComponent:call("showPopupView", 1)
    self:updateTimer()
    if self.m_notFirtEnter and not tolua.isnull(self)  then
        self:refreshView()
    else
        self.m_notFirtEnter = true
    end
end

function ThroneRebuildView:onExit()
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function ThroneRebuildView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("52511233")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function ThroneRebuildView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
        local donateEnd, donateEndTime = self:getMgrIns():isDonateEnd()
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_donateBtn:setEnabled(false)
            self.ui.m_timeActTxt:setString(strTmp)
        elseif not donateEnd then
            self.ui.m_donateBtn:setEnabled(true)
            strTmp = getLang("500107", format_time(donateEndTime))
            self.ui.m_timeActTxt:setString(strTmp)
        else
            self.ui.m_donateBtn:setEnabled(false)
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
        end
    end)
end

function ThroneRebuildView:refreshBox(  )
    local _precessData = self:getMgrIns():getProgressData()
    if _precessData and #_precessData > 0 then
        local listWidth = 580
        local interval = listWidth * 0.85 / #_precessData
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, listWidth, interval)
        if _view then
            self.ui.m_boxNode:removeAllChildren()
            self.ui.m_boxNode:addChild(_view)
        end
    end

    local _precessData2 = self:getMgrIns():getKingdomProgressData()
    if _precessData2 and #_precessData2 > 0 then
        local listWidth = 580
        local interval = listWidth * 0.85 / #_precessData2
        local _view2 = Drequire("game.CommonPopup.CommonProgressView").create(_precessData2, listWidth, interval)
        if _view2 then
            local proNodeTbl = _view2.proNodeTbl
            if not table.isNilOrEmpty(proNodeTbl) then
                _view2.scrollView:setTouchEnabled(false)
                for _,node in ipairs(proNodeTbl) do
                    node.m_boxNode:setVisible(false)
                    node.touchLayer:removeFromParent()
                end
                self.m_kingProNodeTbl = proNodeTbl
            end
            self.ui.m_boxNode2:removeAllChildren()
            self.ui.m_boxNode2:addChild(_view2)
        end
        self.m_KingPrecessData = _precessData2
    end
end

function ThroneRebuildView:onClickDonate(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    local view = Drequire('game.activity.ThroneRebuild.ThroneRebuildDonateView'):create()
    PopupViewController:addPopupInView(view)
end

function ThroneRebuildView:initTableView()
	TableViewSmoker:createView(self.ui, "m_contentTable", "game.activity.ThroneRebuild.ThroneRebuildCell", 
    cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 6, "ThroneRebuildCell")
    self.ui.m_contentTable:setTouchEnabled(false)
end

function ThroneRebuildView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function ThroneRebuildView:onBtnLeft(pSender)
	if utils.delayClickBtn( pSender, MOVE_TIME ) then
		return
	end
	local offset = self.ui.m_contentTable:getContentOffset()
	local pre_x = (math.ceil(-offset.x/CELL_SIZE) - 1) * -CELL_SIZE
	pre_x = pre_x > 0 and 0 or pre_x
    self.ui.m_arrowLeftSpr:setVisible(pre_x ~= 0)
    self.ui.m_arrowRightSpr:setVisible(pre_x ~= self.m_rightMaxOffet)
	self.ui.m_contentTable:setContentOffsetInDuration(ccp(pre_x, 0), MOVE_TIME)
end

function ThroneRebuildView:onBtnRight(pSender)
	if utils.delayClickBtn( pSender, MOVE_TIME ) then
		return
	end
	local offset = self.ui.m_contentTable:getContentOffset()
	local next_x = (math.floor(-offset.x/CELL_SIZE) + 1) * -CELL_SIZE
	next_x = next_x < self.m_rightMaxOffet and self.m_rightMaxOffet or next_x
    self:setArrowShow(next_x)
	self.ui.m_contentTable:setContentOffsetInDuration(ccp(next_x, 0), MOVE_TIME)
end

function ThroneRebuildView:setSkinByIdx(idx)
	local tmpIdx = idx >= CELL_NUM and CELL_NUM or idx
	tmpIdx = tmpIdx < 1 and 1 or tmpIdx
	local offsetx = -CELL_SIZE * (tmpIdx-1)
	self.ui.m_contentTable:setContentOffset(ccp(offsetx, 0))
    self:setArrowShow(offsetx)
end

function ThroneRebuildView:setArrowShow(offsetx)
    self.ui.m_arrowLeftSpr:setVisible(offsetx ~= 0)
    self.ui.m_arrowRightSpr:setVisible(offsetx ~= self.m_rightMaxOffet)
end

function ThroneRebuildView:onClickSkin1()
    self:setSkinByIdx(2)
end

function ThroneRebuildView:onClickSkin2()
    self:setSkinByIdx(3)
end

function ThroneRebuildView:onClickSkin3()
    self:setSkinByIdx(4)
end

return ThroneRebuildView
