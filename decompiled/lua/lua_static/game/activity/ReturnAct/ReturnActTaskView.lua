---回归活动
local ReturnActTaskView = class("ReturnActTaskView", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")


function ReturnActTaskView:ctor(size) 
    self.size = size
    self.ctrl = require("game.activity.ReturnAct.ReturnActCtl").getInstance()
    self.curIndex = 1
    CCLoadSprite:call("loadDynamicResourceByName", "king_return_face1")
    Drequire("game.activity.ReturnAct.ReturnActTaskView_ui"):create(self, 0,size)
end

function ReturnActTaskView:create(size)
    local node = ReturnActTaskView.new(size)
	if node:initNode() then return node end
end

function ReturnActTaskView:initNode( )	
    self.ctrl:setGuidePic(4,self.ui.m_nodeGuide)
    self.ctrl:reqTaskData()
    return true
end

function ReturnActTaskView:onClickBtnBind()
    local text = self.editBox:getText()
    if text == "" then return end
     self.ui.m_btnBind:setEnabled(false)

    self.controller:reqConfirm(text)
end
function ReturnActTaskView:refreshHeadTB(data)
    if self.taskBtnTB then
        return
    end
    self.taskBtnTB = Drequire("game.activity.ReturnAct.ReturnActBtnTB"):create({data = data.taskInfo,cellResName = "ReturnActTaskBtn"},
    self.ui.m_taskBtnNode, function (curIndex)
       --刷新界面
        self.curIndex =  curIndex
        self:refreshTask()
    end)
end

function ReturnActTaskView:refreshUI()
    local data = self.ctrl:getTaskData()
    if table.isNilOrEmpty(data) then
        return
    end
    local isSelectReward = self.ctrl:getIsSelectReward()
    self.ui.m_nodeTask:setVisible(isSelectReward)
    
    if not isSelectReward then
        if not self.isSelectRewardNode then
          self.isSelectRewardNode =  Drequire("game.activity.ReturnAct.ReturnActTaskSelect"):create(self.size,data.bigRewardPool)
          self:addChild(self.isSelectRewardNode)
        end
        self.isSelectRewardNode:refreshUI()
        return
    else
        if self.isSelectRewardNode then
            self.isSelectRewardNode:removeFromParent()
            self.isSelectRewardNode = nil
        end
    end


    self:refreshProgressBox(data)
    self:refreshHeadTB(data)
    self:refreshTask()
end
function ReturnActTaskView:refreshTask()
    local taskInfo =  self.ctrl:getTaskData().taskInfo[self.curIndex]
    if not taskInfo then
        return
    end
    self.ui.m_nodePreview:setVisible(taskInfo.isLogin == "0")
    self.ui.m_tbTask:setVisible(taskInfo.isLogin == "1")
    if taskInfo.isLogin == "1" then
        self.ui:setTableViewDataSource("m_tbTask",taskInfo.dayTaskArray)
    else
        self.ui.m_lb3:setString(getLang("52247471",tonumber(taskInfo.dayNum) + 1))
        self.ui:setTableViewDataSource("m_tbPreView",self:getPreViewData(taskInfo.dayTaskArray))
    end
    
end
function ReturnActTaskView:getPreViewData(taskArr)
    local huoyue = 0
    local len = #taskArr
    for i,v in ipairs(taskArr) do
        huoyue = huoyue + tonumber(v.boxProgressReward)
    end
    local reward = GlobalData:call("getCachedRewardData", tostring(taskArr[len].rewardId))
    local rewardData = arrayToLuaTable(reward)
    table.insert( rewardData, {boxProgressReward = huoyue} )

    return rewardData
end
--进度宝箱
function ReturnActTaskView:refreshProgressBox(data)
    local progressBarSize = self.ui.m_progressNode:getContentSize()
    local viewWidth = progressBarSize.width - 60
    local view =
        createACommonProgressView(
        data.awards,
        data.boxProgress,
        function(one)
            self.ctrl:reqReward(2,one.target,one.index)
        end,
        viewWidth
    )
    if view then
        view:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
        self.ui.m_progressNode:removeAllChildren()
        self.ui.m_progressNode:addChild(view)
    end
end

function ReturnActTaskView:onEnter( )
    self.ctrl:setTimeLeft(self.ui.m_lbTime)
    self.ctrl:getEvent('ReturnActTaskView_refresh'):add(self.refreshUI,self)
	registerScriptObserver(self, self.refreshUI, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function ReturnActTaskView:onExit( )
    self.ctrl:getEvent('ReturnActTaskView_refresh'):remove(self.refreshUI,self)
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
return ReturnActTaskView