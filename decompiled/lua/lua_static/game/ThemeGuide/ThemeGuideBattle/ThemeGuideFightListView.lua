-- @Author: yanwei
-- @Date: 2022-02-21 16:45:41
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-21 16:45:41
-- 章节列表
local ThemeGuideFightListView = class('ThemeGuideFightListView', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local ThemeGuideFightController = require("game.ThemeGuide.ThemeGuideBattle.ThemeGuideFightController")
local ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl")
local ThemeGuideFightListCell = class('ThemeGuideFightListCell', CCTableViewCell)
local DungeonBase = Drequire('game.dungeon.DungeonBase')

function ThemeGuideFightListView:create()
    local view = ThemeGuideFightListView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuide_bg_face_0")
    CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuide_pve_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuide_general_face")
    cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/dungeon_face.plist')
    utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideFightListView.ccbi",1,nil,true,
        {'onClickMain', 'onClickInstance'})
    if view:initView() then
        return view
    end
end

function ThemeGuideFightListView:initView()
    luaXmlController:updateLuaPath(true)
    self.control = DungeonController:getInstance()
    self.themeControl = ThemeGuideFightController:getInstance()
    self.dungeonModel = self.control:getDungeonModel()
    self.m_idx = 1
    self.m_state = 0
    local titleName = getLang('684361')--684361=击杀海盗
    local themeConfig = self.themeControl:getThemeConfig()
	if themeConfig and themeConfig.activity_name then
        titleName = getLang(themeConfig.activity_name)
	end
    self.ui.m_titleTxt:setString(titleName)
    return true
end

function ThemeGuideFightListView:updateView()
    if self.m_state<2 then
        return
    end
    self.m_listData = self.dungeonModel:getChapterList(PVE_TYPE.ThemeGuide)
    --head
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local info_name = playerInfo:getProperty("name")
    local headIcon = DungeonBase:createPlayerHeader(90)
    self.ui.m_nodeHead1:removeAllChildren()
    self.ui.m_nodeHead1:addChild(headIcon)
    self.ui.m_lblName1:setString(info_name)
    if #self.m_listData>0 then
        local data = self.m_listData[1]
        local boss = data.config.boss
        boss = string.split(boss, ';')
        self.ui.m_lblDesc:setString(getLang(data.config.dialog))
        if #boss>=2 then
            self.ui.m_sprHead2:setSpriteFrame(CCLoadSprite:call("loadResource", boss[1]..'.png'))
            CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_sprHead2, 110, false)
            self.ui.m_lblName2:setString(getLang(boss[2]))
        end
    end
    --倒计时
    self:initEndTime()
    --content
    if not self.m_tableView then
        self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self, cellTouch = true})
    end
    Utils.reloadData(self.m_tableView)
end

function ThemeGuideFightListView:setMaskHead(content)
    local bg = CCLoadSprite:createSprite("army_icon_bg.png");
    local clip = ClipWithShapeNode:call("create")
    clip:call("setStencil", bg)
    clip:addChild(content)
    clip:call("setAlphaThreshold", 0.1)
    -- 有透明度的显示
    clip:call("setInverted", false)
    return clip
end

function ThemeGuideFightListView:initEndTime()
    --lefttime
    local startTime = 0
    local endTime = 0
	local themeConfig = self.themeControl:getThemeConfig()
	if themeConfig then
		startTime = Utils.formatDateToTime(themeConfig.start)
		endTime = Utils.formatDateToTime(themeConfig["end"])
	end
    self.m_startTime = startTime
    self.m_endTime = endTime
    local now = getWorldTime()
	if self.m_startTime <= now and now < self.m_endTime then -- 进行中
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
        self.m_entry = scheduleLuaScriptFunc(self, self.updateTime)
    elseif self.m_startTime < self.m_endTime and self.m_endTime <= now then -- 已结束
        self.ui.m_lblTime:setString(getLang("4249604"))
    else -- 未开始或者没有数据
        local langId = "4249603"
        self.ui.m_lblTime:setString(getLang(langId))
    end
end

function ThemeGuideFightListView:updateTime()
    -- 刷新时间
    local now = getWorldTime()
    local leftTime = self.m_endTime - now
    if leftTime>=0 then -- 进行中
        leftTime = math.max(leftTime, 0)
        self.ui.m_lblTime:setString(CC_SECTOA(leftTime))
    else
        -- refresh
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
    end
end

function ThemeGuideFightListView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = ThemeGuideFightListCell:create()
    end
    cell:refreshCell(self.m_listData[idx+1], idx)
    return cell
end

function ThemeGuideFightListView:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function ThemeGuideFightListView:cellSizeForTable(tab, idx)
    return 640, 220
end

function ThemeGuideFightListView:tableCellTouched(tab, cell)
    if cell then
        cell:touchCell()
    end
end

function ThemeGuideFightListView:onInfo(tbl)
    -- pve信息
    self.m_state = self.m_state + 1
    self:updateView()
end

function ThemeGuideFightListView:onPower()
    -- 战力
    self.m_state = self.m_state + 1
    self:updateView()
end

function ThemeGuideFightListView:onEnter()
    gNotifierCenter:listen(Events.DungeonOnInfo, self.onInfo, self)
    gNotifierCenter:listen(Events.ThemeGuideOnPower, self.onPower, self)
    self.m_state = 0
    local themectl = ThemeGuideCtl:getInstance()
    if themectl:getThemeAddPower()<0 then
        themectl:requestThemenPower()
    else
        self.m_state = self.m_state+1
    end
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqInfoType(PVE_TYPE.ThemeGuide)

end

function ThemeGuideFightListView:onExit()
    gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "MsgTheHeavensInfoCommand")
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end

-- 获取引导结点
function ThemeGuideFightListView:getGuideNode( key )
	if key == 'LUA_DL_cell' then
        return nil
	elseif key == 'LUA_DL_back' or key == 'AC_back' then
		return UIComponent:call("getInstance"):getProperty("m_popupReturnBtn")
	end
end
------------------cell---------------
function ThemeGuideFightListCell:create()
    local cell = ThemeGuideFightListCell.new()
    CCBLoadFile('ThemeGuideFightListCell', cell)
    cell:initCell()
    return cell
end

function ThemeGuideFightListCell:initCell()
    registerNodeEventHandler(self)
    self.control = DungeonController:getInstance()
    self.dungeonModel = self.control:getDungeonModel()
    self.m_lblRwd:setString(getLang('52441224')) --可获得奖励
end

function ThemeGuideFightListCell:refreshCell(info, idx)
    self.m_info = info
    self.m_lblTitle:setString(getLang(info.config.name))
    local open = info.open
    self.m_nodeRwd:removeAllChildren()
    self.m_nodeUnLock:setVisible(open)
    self.m_nodeLock:setVisible(not open)
    CCCommonUtilsForLua:setSpriteGray(self.m_bg, not open)
    local bg = 'ytlds_haidao_huadong3'
    if open then
        local c_info = self.dungeonModel:getChapterProgress(info.config.id)
        self.m_lblProgress:setString(table.concat({'(', c_info.now, '/', c_info.total, ')'}, ''))
        local perfect = c_info.now == c_info.total
        self.m_nodePerfect:setVisible(false)
        bg = 'ytlds_haidao_huadong1'
        if perfect then
            bg = 'ytlds_haidao_huadong2'
        end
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
    self.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", bg..'.png'))
end

function ThemeGuideFightListCell:getReward()
    -- 获取奖励
    self.m_rewards = {self.m_info.config.rewardshow}
    XEvtTimer:getMultiReward(self.m_rewards, function()
        self:showRewards()
    end)
end

function ThemeGuideFightListCell:showRewards()
    -- 展示奖励
    local cellWidth = 80
    local space = 10
    local ui_cfg = {"icon_kuang.png",
        65,1 }--,{cc.c3b(255, 255, 255),16}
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

function ThemeGuideFightListCell:touchCell()
    if not self.m_info.open then
        return
    end
    local view = Drequire('game.ThemeGuide.ThemeGuideBattle.ThemeGuideFightMainView'):create(self.m_info)
    PopupViewController:addPopupInView(view)
end

function ThemeGuideFightListCell:getGuideNode()
    return self.m_nodeGuide    
end

return ThemeGuideFightListView