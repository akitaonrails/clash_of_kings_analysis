-- @Author:fenghaibin 
-- @Date: 2021-09-09
-- @Description: 狂欢皮肤解锁 主页面

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local CarnivalSkinView = class("CarnivalSkinView", function() 
    return cc.Layer:create() 
end)

function CarnivalSkinView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"CarnivalSkinView.ccbi",0,viewSize,true,
    {'onClickBtnFaq'})
	self:initView() 
end

function CarnivalSkinView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.CarnivalSkin.CarnivalSkinMgr").getInstance()
    end
    return self.m_mgrIns
end

function CarnivalSkinView:initView()
    self:initStaticTxt()
    self:initTableView()
    self:initActTime()
    self:getMgrIns():getEvent('refreshView'):add(self.refreshView,self)
    self:getMgrIns():reqData()

    -- 任务系统需每日刷新
    local delayTime = GlobalDataCtr.getTomorrowTime()-getTimeStamp()
    local tAct = cc.Sequence:create(utils.getDelayAction( delayTime > 0 and delayTime or 5, function (  )
        self:getMgrIns():reqData()
    end ))
end

function CarnivalSkinView:initStaticTxt()
    local staticTextArr = {
		{self.ui.m_headTxt,getLang('52246943') },
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
end

function CarnivalSkinView:initActTime()
	local obj = ActivityController:call("getActObj", self:getMgrIns():getActId())
	local nowtime = getWorldTime()
	if obj then
		local startTime = tonumber(obj:getProperty("startTime"))
		local endTime = tonumber(obj:getProperty("endTime"))
		local s_time = startTime
		local e_time = endTime - 1	--活动结束时间临界值处理
		local s_mStr = os.date("!%Y.%m.%d",s_time)
		local e_mStr = os.date("!%Y.%m.%d",e_time)
		local timeStr = s_mStr .. "-" .. e_mStr
		self.ui.m_timeActTxt:setString(getLang('9461431') .. timeStr) --9461431=活动时间：
    else
        self.ui.m_timeActTxt:setString(getLang('5600250'))
	end
end
function CarnivalSkinView:refreshView(data)
    if table.isNilOrEmpty(data) then
        return
    end
    self.m_tableView:reloadData()

    local rwdSkin, idx = self:getMgrIns():getInSelectReward()
    if not table.isNilOrEmpty(rwdSkin) then
        if not self.m_initTaskView then
            self.m_initTaskView = true
            local cellIdx = idx - 1
            self:clickGetSkin( cellIdx < 0 and 0 or cellIdx )
        end
        -- 681927=进行中
        self.ui.m_processTxt:setString(getLang('681927') .. ': 1/1')
    else
        self.ui.m_processTxt:setString(getLang('681927') .. ': 0/1')
    end

end

function CarnivalSkinView:onCleanup()
    self:getMgrIns():getEvent('refreshView'):remove(self.refreshView,self)
end

function CarnivalSkinView:initTableView( )
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    -- self.m_tableView:reloadData()
    self.ui.m_listNode:addChild(self.m_tableView)
end

function CarnivalSkinView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    local skinRwdTbl = self:getMgrIns():getSkinRwdTbl()
    if luaIdx > #skinRwdTbl then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.WelfareIntegrate.CarnivalSkin.CarnivalSkinCell"):create() 
    end
    local params = {
        parentIns = self,
        skinRwd = skinRwdTbl[luaIdx],
    } 
    cell:refreshCell(params, idx)
    return cell
end

function CarnivalSkinView:numberOfCellsInTableView()
    local skinRwdTbl = self:getMgrIns():getSkinRwdTbl()
    return math.ceil(#skinRwdTbl / 2)
    -- return 5
end

function CarnivalSkinView:numberOfGridsInCell()
    return 2
end

function CarnivalSkinView:gridSizeForTable()
    return 320, 250
end

function CarnivalSkinView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("52246942")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function CarnivalSkinView:clickGetSkin(idx)
    local skinRwdTbl = self:getMgrIns():getSkinRwdTbl()
    local luaIdx = idx + 1
    if not self.m_hadInitTaskView then
        self.m_hadInitTaskView = true
        local params = {
            parentIns = self,
            viewSize = self.ui.m_contentTask:getContentSize(),
            skinRwd = skinRwdTbl[luaIdx],
        } 
        local view = Drequire("game.WelfareIntegrate.CarnivalSkin.CarnivalSkinTask"):create(params)
        self.ui.m_contentTask:addChild(view)
        self.m_taskView = view
    else
        self.m_taskView:refreshView({skinRwd = skinRwdTbl[luaIdx],})
    end
    self.ui.m_listNode:setVisible(false)
    self.ui.m_baseNode:setVisible(false)
    self.ui.m_contentTask:setVisible(true)
end

function CarnivalSkinView:clickBackMain()
    self.ui.m_listNode:setVisible(true)
    self.ui.m_baseNode:setVisible(true)
    self.ui.m_contentTask:setVisible(false)
end

return CarnivalSkinView