---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 任务展示视图
---------------------------------------------------------------------------------------------
local PveEntranceRank = class("PveEntranceRank", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEntranceRank:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"PveEntranceRank.ccbi",0,nil,true,{
        'onClickBtnFaq'
    })
	self:initView()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图
---------------------------------------------------------------------------------------------
function PveEntranceRank:initView()
    self.m_pveEntranceMgr = PveEntranceMgr.getInstance()
    self.m_commond = self.m_pveEntranceMgr:getEntranceCommod()
    self.m_query = self.m_pveEntranceMgr:getEntranceQuery()
    gNotifierCenter:listen(PveEntranceEvents.ON_ENTRANCE_RANK_DATA_BACK, self.refreshView, self)
    self:initTableView()
    self.m_rankCurPage = 0
    self:initStaticTxt()
    self.m_commond:cleanRankData()
    self.m_commond:reqRankFirstData()
end
---------------------------------------------------------------------------------------------
-- initStaticTxt -- 初始化静态文字
---------------------------------------------------------------------------------------------
function PveEntranceRank:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_textTitle1, getLang('52630595')},
        -- {self.ui.m_textTitle2, getLang('52630596')},    --52630596=基础战斗力
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
    local buttonTextArr = {
        -- 52630588=报名
        -- {self.ui.m_btnSignUp, getLang('52630588')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveEntranceRank:refreshView()
    local pageMapData = self.m_query:getRankData()
    if not pageMapData then
        return
    end
    local listData = {}
    for _,pageData in pairs(pageMapData) do
        for k,v in ipairs(pageData) do
            table.insert(listData,v)
        end
    end
    table.sort(listData,function(a,b)
        return atoi(a.rank) < atoi(b.rank)
    end)
    table.insert(listData, {
        parentViewIns = self,
        isMorCell = true
    })
    self:setTableViewDataSource('m_listView', listData)
    -- 设置标题
    local data = self.m_query:getData()
    if not table.isNilOrEmpty(data) then
        self.m_data = data
        local curStatus = atoi(data.status)
        self.m_curStatus = curStatus
        if curStatus == PveStage.WAITING_STAGE then
            self.ui.m_textTitle2:setString(getLang('52630596'))
        elseif curStatus == PveStage.MATCHING_STAGE then
            self.ui.m_textTitle2:setString(getLang('105356'))  -- 105356=已加入
        end
        self:updateTimer()
    end
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveEntranceRank:onEnter()
    -- 52630590=报名榜
    self.ui.m_titleTxt:setString(getLang('52630590'))
    UIComponent:call("showPopupView", 1)
    self:call("showCloseBtn", true)
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图  
---------------------------------------------------------------------------------------------
function PveEntranceRank:onExit()
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveEntranceRank:onCleanup()
    gNotifierCenter:ignoreScope(self)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end
---------------------------------------------------------------------------------------------
-- onClickBtnFaq -- 点击说明
---------------------------------------------------------------------------------------------
function PveEntranceRank:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("52630597") --52630597=参与说明
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化tableview
---------------------------------------------------------------------------------------------
function PveEntranceRank:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.PVE2023.PveEntrance.View.PveEntranceRankCell", 1, 5, "PveEntranceRankCell")
end
---------------------------------------------------------------------------------------------
-- refreshTableViewData -- 刷新tableview，记录位移offset
---------------------------------------------------------------------------------------------
function PveEntranceRank:setTableViewDataSource(tvName, data)
    local oriMaxOffset = utils.getTableViewMaxOffset(self.ui.m_listView)
    local offset = self.ui.m_listView:getContentOffset()
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        local tmp = oriMaxOffset - offset.y
        local curMaxOffset = utils.getTableViewMaxOffset(self.ui.m_listView)
        offset.y = curMaxOffset - tmp
        self.ui.m_listView:setContentOffset(offset)
    end
end
---------------------------------------------------------------------------------------------
-- getRankPageData -- 分页获取排行榜数据
---------------------------------------------------------------------------------------------
function PveEntranceRank:getRankPageData()
    self.m_rankCurPage = self.m_rankCurPage + 1
    self.m_commond:reqRankData(self.m_rankCurPage)
end
---------------------------------------------------------------------------------------------
-- updateTimer -- 更新倒计时
---------------------------------------------------------------------------------------------
function PveEntranceRank:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    local endTime = tonumber(self.m_data.rankInvalidTime or 0) / 1000
    if self.m_curStatus == PveStage.WAITING_STAGE then
        endTime = tonumber(self.m_data.endTime or 0) / 1000
    end
    self.timerId = XEvtTimer:createCounterTimer(endTime, function(last)
        if last > 0 then
            local curStatus = self.m_curStatus
            local myRank = self.m_query:getMyRankData()
            if curStatus == PveStage.WAITING_STAGE then
                -- 52630591=我的排行：{0}\n结束：{0}
                myRank = myRank <= 0 and getLang('52630593') or myRank
                self.ui.m_rankText:setString(getLang('52630591', myRank, format_time(last)))
            elseif self.m_data.isJoin == '1' then
                -- 52630576=已进入
                self.ui.m_rankText:setString(getLang('52630576'))
            elseif myRank > 0 then
                -- 52630598=已进入报名榜\n{0}后过期
                self.ui.m_rankText:setString(getLang('52630598', format_time(last)))
            else
                self.ui.m_rankText:setString(getLang('52630593'))
            end
        else
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
        end
    end)
end
return PveEntranceRank
