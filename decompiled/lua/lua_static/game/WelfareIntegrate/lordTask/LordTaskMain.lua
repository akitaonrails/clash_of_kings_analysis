-- @Author: yanwei
-- @Date: 2022-06-16 17:52:14
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-06-16 17:52:14
-- 领主任务主界面节点
local LordTaskMain = class('LordTaskMain', cc.Layer)
local Utils = Drequire('game.formationTrain.utils.Utils')
local MainState = {
    Close = 1,--关闭状态
    Open = 2,--开启状态
}

function LordTaskMain:create(parent)
    cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/lordTask_face.plist')
    local node = LordTaskMain.new()
    CCBLoadFile('LordTaskMain', node)
    node:initView(parent)
    return node
end

function LordTaskMain:initView(parent)
    self.m_parent = parent
    self:setPosition(cc.p(45, -380))
    -- registerTouchHandler(self)
    registerNodeEventHandler(self)
    self.control = LordTaskController:getInstance()
    self.m_state = MainState.Open
    self.m_tableView = nil
    self.m_listData = {}
    self:updateView()
end

function LordTaskMain:updateView()
    self:updateShow()
    self:updateRedPoint()
    self:updateDetail()

end

function LordTaskMain:updateShow()
    self.m_open = self.control:checkMainOpen()
    self:setVisible(self.m_open)
    self:updatePreview()
end

function LordTaskMain:updateRedPoint()
    local num = self.control:getMainTipsCount()
    self.m_redPoint:setVisible(num>0)
end

function LordTaskMain:updateDetail()
    self.m_nodeDetail:setVisible(self.m_state==MainState.Open)
    self.m_btnSwallow:setVisible(self.m_state==MainState.Open)
    if self.m_state==MainState.Close then
        return
    end
    if not self.control:isLoadData() then
        return
    end
    if not self.m_tableView then
        self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self, cellTouch = true})
    end
    self.m_listData = self.control:getShowTaskList()
    Utils.reloadData(self.m_tableView)

    self:runTipAction()
end

function LordTaskMain:updatePreview()
    -- 主界面preview按钮
    if SceneController:call("getCurrentSceneId") ~= SCENE_ID_MAIN then
        return
    end
    local i_Post = 1
    if not self:isVisible() then
        i_Post = 0
    elseif self.m_state==MainState.Close then
        i_Post = 0
    end
    CCSafeNotificationCenter:postNotification("update_preview_info_node", CCInteger:create(i_Post))
end

function LordTaskMain:onSceneChanged(sceneId)
    -- 场景切换
    self:updateShow()
end

function LordTaskMain:runTipAction()
    -- 指示动画
    local state = self.control:haveTip()
    self.m_nodeTip:stopAllActions()
    self.m_nodeTip:setVisible(state)
    if not state then
        return
    end
    local startX = 81
    local startY = -95
    self.m_nodeTip:setPosition(ccp(startX, startY))
    local moveTo1 = cc.MoveTo:create(0.5, ccp(startX-16, startY-10))
    local moveTo2 = cc.MoveTo:create(0.5, ccp(startX, startY))
    local rpt = cc.RepeatForever:create(cc.Sequence:create(moveTo1, moveTo2))
    self.m_nodeTip:runAction(rpt)
end

function LordTaskMain:onTouchBegan(x,y)
    if self.m_state == MainState.Close then
        return false
    end
    if not self:isVisible() then
        return false
    end
    if touchInside(self.m_nodeTouch, x, y) then
        return true
    end
end

function LordTaskMain:onTouchMoved(x,y)
    
end

function LordTaskMain:onTouchEnded(x,y)
    
end

function LordTaskMain:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.WelfareIntegrate.lordTask.LordTaskMainCell'):create()
    end
    cell:refreshCell(self.m_listData[idx+1], idx)
    return cell
end

function LordTaskMain:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function LordTaskMain:cellSizeForTable(tab, idx)
    return 200, 100
end

function LordTaskMain:tableCellTouched(tab, cell)
    -- if cell then
        -- cell:cellTouch()
    -- end
end
--详情
function LordTaskMain:onClickDetail()
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create({firstViewKey = "lordTask"})
    PopupViewController:addPopupInView(view)
end
--显示
function LordTaskMain:onClickMain()
    if self.m_state == MainState.Open then
        return
    end
    self.m_state = MainState.Open
    self:updateView()
    self.m_nodeDetail:setScale(0)
    self.m_nodeDetail:runAction(cc.ScaleTo:create(0.2, 1))
end
--隐藏
function LordTaskMain:onClickHide()
    if self.m_state == MainState.Close then
        return
    end
    self.m_state = MainState.Close
    self.m_nodeDetail:runAction(cc.Sequence:create(cc.ScaleTo:create(0.2, 0), cc.CallFunc:create(function ()
        self:updateView()
    end)))
end

function LordTaskMain:onEnter()
    gNotifierCenter:listen(Events.LordTaskClickCheck, self.updateShow, self)
    gNotifierCenter:listen(Events.LordTaskOnData, self.updateView, self)
    gNotifierCenter:listen(Events.LordTaskOnRewardTask, self.updateView, self)
    gNotifierCenter:listen(Events.LordTaskOnChangeTask, self.updateView, self)
    gNotifierCenter:listen(Events.LordTaskClickTask, self.runTipAction, self)
end

function LordTaskMain:onExit()
    gNotifierCenter:ignoreScope(self)
end

return LordTaskMain