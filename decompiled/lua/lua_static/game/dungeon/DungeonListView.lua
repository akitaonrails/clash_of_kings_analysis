-- @Author: yanwei
-- @Date: 2022-02-21 16:45:41
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-21 16:45:41
-- 章节列表
local DungeonListView = class('DungeonListView', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local TheHeavensController = require("game.TheHeavens.TheHeavensController")
local DungeonListCell = class('DungeonListCell', CCTableViewCell)

function DungeonListView:create()
    local view = DungeonListView.new()
    -- CCLoadSprite:call("loadDynamicResourceByName", "dungeon_face")
    cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/dungeon_face.plist')
    utils.getExtendClass( "Template_ui" ):create(view,"DungeonListView.ccbi",1,nil,true,
        {'onClickMain', 'onClickInstance'})
    if view:initView() then
        return view
    end
end

function DungeonListView:initView()
    luaXmlController:updateLuaPath(true)
    self.control = DungeonController:getInstance()
    self.dungeonModel = self.control:getDungeonModel()
    self.m_idx = 1
    self.ui.m_titleTxt:setString(getLang('52441221'))
    self.ui.m_lblTab1:setString(getLang('52441222'))
    self.ui.m_lblTab2:setString(getLang('52441223'))
    return true
end

function DungeonListView:updateView()
    if self.m_state<2 then
        return
    end
    local node = {self.ui.m_nodeMain, self.ui.m_nodeInstance}
    for i = 1, 2 do
        self.ui['m_btnTab'..i]:setEnabled(i ~= self.m_idx)
        node[i]:setVisible(i == self.m_idx)
    end
    if self.m_idx == 1 then
        if not self.m_tableView then
            self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self, cellTouch = true})
        end
        self.m_listData = self.dungeonModel:getChapterList()
        Utils.reloadData(self.m_tableView)
    else

    end
end

function DungeonListView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = DungeonListCell:create()
    end
    cell:refreshCell(self.m_listData[idx+1], idx)
    return cell
end

function DungeonListView:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function DungeonListView:cellSizeForTable(tab, idx)
    return 640, 220
end

function DungeonListView:tableCellTouched(tab, cell)
    if cell then
        cell:touchCell()
    end
end

function DungeonListView:onClickMain()
    self.m_idx = 1
    self:updateView()
end

function DungeonListView:onClickInstance()
    -- self.m_idx = 2
    -- self:updateView()
    -- 146313=功能暂未开放，敬请期待！
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
end

function DungeonListView:onInfo(tbl)
    -- pve信息
    self.m_state = self.m_state+1
    self:updateView()
end

function DungeonListView:onTheHeavensInfo()
    -- 天空之境信息
    self.m_state = self.m_state+1
    self:updateView()
end

function DungeonListView:onEnter()
    gNotifierCenter:listen(Events.DungeonOnInfo, self.onInfo, self)
    registerScriptObserver(self, self.onTheHeavensInfo, "MsgTheHeavensInfoCommand")
    self.m_state = 0
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqInfo()
    TheHeavensController:getInstance():requestTheHeavensInfoData()

end

function DungeonListView:onExit()
    gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "MsgTheHeavensInfoCommand")
end

-- 获取引导结点
function DungeonListView:getGuideNode( key )
	if key == 'LUA_DL_cell' then
        if self.m_tableView then
            return nil
        end
	elseif key == 'LUA_DL_back' or key == 'AC_back' then
		return UIComponent:call("getInstance"):getProperty("m_popupReturnBtn")
	end
end
------------------cell---------------
function DungeonListCell:create()
    local cell = DungeonListCell.new()
    CCBLoadFile('DungeonListCell', cell)
    cell:initCell()
    return cell
end

function DungeonListCell:initCell()
    registerNodeEventHandler(self)
    self.control = DungeonController:getInstance()
    self.dungeonModel = self.control:getDungeonModel()
    self.m_lblRwd:setString(getLang('52441224')) --可获得奖励
end

function DungeonListCell:refreshCell(info, idx)
    self.m_info = info
    self.m_lblTitle:setString(getLang(info.config.name))
    local open = info.open
    self.m_nodeRwd:removeAllChildren()
    self.m_nodeUnLock:setVisible(open)
    self.m_nodeLock:setVisible(not open)
    CCCommonUtilsForLua:setSpriteGray(self.m_bg, not open)
    if open then
        local c_info = self.dungeonModel:getChapterProgress(info.config.id)
        self.m_lblProgress:setString(table.concat({'(', c_info.now, '/', c_info.total, ')'}, ''))
        local perfect = c_info.now == c_info.total
        self.m_nodePerfect:setVisible(perfect)
        local bg = 'pve_list2'
        if perfect then
            bg = 'pve_list'
        end
        self.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", bg..'.png'))
        --rwd
        self:getReward()
    else
        local task = info.task
        local _idx = 1
        for i,v in ipairs(task) do
            if not v.done then
                local lbl = self['m_lblUnLock'.._idx]
                if lbl then
                    lbl:setVisible(true)
                    lbl:setString(v.dialog)
                end
                _idx = _idx+1
            end
        end
        local maxTask = 2
        for i = _idx, maxTask do
            local lbl = self['m_lblUnLock'.._idx]
            if lbl then
                lbl:setVisible(false)
            end
        end
    end
end

function DungeonListCell:getReward()
    -- 获取奖励
    self.m_rewards = {self.m_info.config.rewardshow}
    XEvtTimer:getMultiReward(self.m_rewards, function()
        self:showRewards()
    end)
end

function DungeonListCell:showRewards()
    -- 展示奖励
    local cellWidth = 80
    local space = 10
    local ui_cfg = {"icon_kuang.png",
        65,1}--,{cc.c3b(255, 255, 255),16} 
    for i,v in ipairs(self.m_rewards) do
        XEvtTimer:getRewardById(self.m_rewards[i], function(rwdData)
            local width = #rwdData*cellWidth
            if #rwdData>0 then
                width = width + (#rwdData-1)*space
            end
            local start = -width/2+cellWidth/2
            for _, item in ipairs(rwdData) do
                local rwdNode = utils.makeGoodsIcon(item, nil, nil, ui_cfg)
                local sprNode = rwdNode.m_sprNode
                local touchLayer = sprNode:getChildByName('touchLayer')
                touchLayer:setSwallowsTouches(true)
                self.m_nodeRwd:addChild(rwdNode)
                rwdNode:setPositionX(start)
                start = start + cellWidth+ space
            end
        end)
    end
end

function DungeonListCell:touchCell()
    if not self.m_info.open then
        return
    end
    local view = Drequire('game.dungeon.DungeonMainView'):create(self.m_info)
    PopupViewController:addPopupInView(view)
end

function DungeonListCell:getGuideNode()
    return self.m_nodeGuide    
end

return DungeonListView