-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-14 13:08:43
local DragonSoulChaserView = class("DragonSoulChaserView", PopupBaseView, utils.getAutoManageClass())

DragonSoulChaserView.__index = DragonSoulChaserView

function DragonSoulChaserView:ctor()
end
   

function DragonSoulChaserView:create()
    local view = DragonSoulChaserView.new()
    Drequire("game.activity.DragonSoulChaser.DragonSoulChaserView_ui"):create(view, 0)
    if view:initView() then return view end
end

function DragonSoulChaserView:onEnter()
	-- self:setTitleName(getLang("9461058"))

	UIComponent:call("showPopupView", 1)
	-- UIComponent:call("showPopupView", 1)
	self.ui.m_labelTitle:setString(getLang("9461058"))
end

function DragonSoulChaserView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function DragonSoulChaserView:onExit()
  
end

function DragonSoulChaserView:onCleanup(  )
	if not self.m_cleanUse then
		self.m_cleanUse = true
		self.m_mgrIns:getInfoEvent():remove(self.onInfoResp,self)
	end
end

function DragonSoulChaserView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
    
	self.m_mgrIns = DataController.DragonSoulChaserMgrInst

	self.m_mgrIns:getInfoEvent():add(self.onInfoResp,self)
	self.m_mgrIns:requestInfo()


	self:updateView()

    local _,leftTime = ActivityController.getInstance():isActivityOpenWithTime(self.m_mgrIns:getActId())
    if leftTime and leftTime > 0 then
        local timeComp = self.m_cdComp
        if not timeComp then
            timeComp = utils.attachCDForLabel(self.ui.m_timeTxt,leftTime,nil,nil,getLang("561006",''))
            self:autoManageNode(timeComp)
            self.m_cdComp = timeComp
        else
            timeComp:reset(leftTime)
        end
    end

    utils.attachBackFrom(self,"57420")
    return true
end

-- 更新界面
function DragonSoulChaserView:updateView( )

    self:updateProgressView()
    -- 任务列表
    self:updateTaskView()
end

function DragonSoulChaserView:updateProgressView()

    -- 进度宝箱
    local _precessData = self.m_mgrIns:getProgressData()
	if _precessData and #(_precessData) > 0 then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 600)
        if _view then
            self.ui.m_nodeProgress:removeAllChildren()
            self.ui.m_nodeProgress:addChild(_view)
        end
    end

    local score = self.m_mgrIns:getMyScore() or 0
    local str = getLang("9461045", score)
    self.ui.m_myScoreLabel:setString(str)
end

function DragonSoulChaserView:updateTaskView()
    self.ui.m_nodeTask:removeAllChildren()
    local tasksData = self.m_mgrIns:getTaskData()
    if tasksData and tasksData.taskArr then
    	tasksData.viewSize = self.ui.m_nodeTask:getContentSize()
        
        local _taskListView = Drequire("game.activity.DragonSoulChaser.DragonSoulTaskView"):create(
            self.ui.m_nodeTask:getContentSize(), 
            tasksData, 
            1)
        self.ui.m_nodeTask:addChild(_taskListView)
    end
end

function DragonSoulChaserView:onInfoResp( tbl )
	self:updateView()
end

function DragonSoulChaserView:onClickBtnFaq(pSender, event)
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461072")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return DragonSoulChaserView