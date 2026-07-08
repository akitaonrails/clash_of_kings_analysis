-- @Author: yanwei
-- @Date: 2022-06-16 11:35:42
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-06-16 11:35:42
-- 日常中领主活动
local LordTaskNode = class('LordTaskNode', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')

function LordTaskNode:create(viewSize)
    --加载任务图标
    CCLoadSprite:call("loadDynamicResourceByName", "NightCityScene_face")
    CCLoadSprite:call("doResourceByCommonIndex", 1, true)
    CCLoadSprite:call("loadDynamicResourceByName", "GuideGrow_face")
    CCLoadSprite:call("loadDynamicResourceByName", "newHero")
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("loadDynamicResourceByName", "NightPetIcon_face")
    HeroBadgeController:getInstance():loadBadgeRes()
    CCLoadSprite:call("loadDynamicResourceByName", "equipment")

    cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/lordTask_face.plist')
    local view = LordTaskNode.new()
    CCBLoadFile('LordTaskNode', view, viewSize)
    if view:initView() then
        return view
    end
end

function LordTaskNode:initView()
    registerNodeEventHandler(self)
    self.control = LordTaskController:getInstance()
    self.m_listData = {}
    self.m_progressOffset = cc.p(0,0)
    self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self})
    if self.control:isLoadData() then
        self:updateView()
    else
        self.control:reqData()
    end

    self.m_lblCheck:setString(getLang('52560001'))--52560001=隐藏功能按钮
    self.m_lblTitle:setString(getLang('182250'))--182250=领主任务
    return true
end

function LordTaskNode:updateView()
    self:updatePlot()
    self:updateCheck()
    self:updateTask()
    self:updateProgressView()
end

function LordTaskNode:updatePlot()
    --故事情节
    local plot = self.control:getTaskPlot()
    if string.isNilOrEmpty(plot) then
        return
    end
    local content = CCCommonUtilsForLua:getPropByIdGroup("plot", plot, "content")
    local name = CCCommonUtilsForLua:getPropByIdGroup("plot", plot, "name")
    local figure = CCCommonUtilsForLua:getPropByIdGroup("plot", plot, "figure")
    self.m_npcContent:setString(getLang(content))
    self.m_npcName:setString(getLang(name))
    figure = SpecialDynamicResController:call("getInstance"):call("getSpecialImage", figure)
    figure = figure..'.png'
    self.m_npcSpr:setSpriteFrame(CCLoadSprite:call("loadResource", figure))
end

function LordTaskNode:updateCheck()
    local state = self.control:getCheckState()
    self.m_selectSpr:setVisible(state == '1')
end

function LordTaskNode:updateTask()
    self.m_listData = self.control:getShowTaskList()
    Utils.reloadData(self.m_tableView)
end

function LordTaskNode:updateProgressView()
    -- 进度奖励
    --52560002=累计完成领主任务数量：{0}
    local taskData = self.control:getTaskData()
    self.m_lblTips:setString(getLang('52560002', taskData.curProgress or 0))
    local _precessData = self.control:getProcessData()
    for i,v in ipairs(_precessData) do
        v.getRewardFunc = function ()
            self:getReward(v)
            if self.m_commonProgressView then
                self.m_progressOffset = self.m_commonProgressView:getContentOffset()
            end
        end
        v.CommonProgressNode = Drequire('game.WelfareIntegrate.lordTask.LordTaskProgressNode')
    end

    if _precessData and #(_precessData) > 0 then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 600)
        if _view then
            self.m_progressNode:removeAllChildren()
            self.m_progressNode:addChild(_view)
            self.m_commonProgressView = _view
            self.m_commonProgressView:setContentOffset(self.m_progressOffset)
        end
    end
end

function LordTaskNode:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.WelfareIntegrate.lordTask.LordTaskNodeCell'):create()
    end
    cell:refreshCell(self.m_listData[idx+1], idx)
    return cell
end

function LordTaskNode:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function LordTaskNode:cellSizeForTable(tab, idx)
    return 640, 170
end

function LordTaskNode:getReward(data)
    -- 点击领奖
    local index = data.index --阶段
    self.control:reqRewardProcess(index)
end

function LordTaskNode:onClickCheck()
    -- check
    local state = '1'
    if self.m_selectSpr:isVisible() then
        state = '0'
    end
    self.control:setCheckState(state)
    self:updateCheck()
    -- gNotifierCenter:trigger(Events.LordTaskClickCheck)
end

function LordTaskNode:onRewardProcess()
    -- 领取进度奖励
    self:updateProgressView()
end

function LordTaskNode:onEnter()
    gNotifierCenter:listen(Events.LordTaskOnData, self.updateView, self)
    gNotifierCenter:listen(Events.LordTaskOnRewardTask, self.updateView, self)
    gNotifierCenter:listen(Events.LordTaskOnChangeTask, self.updateView, self)
    gNotifierCenter:listen(Events.LordTaskOnRewardProcess, self.onRewardProcess, self)
end

function LordTaskNode:onExit()
    gNotifierCenter:ignoreScope(self)
end

return LordTaskNode