-- @Author: yanwei
-- @Date: 2021-02-25 18:32:29
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-02-25 18:32:29
-- 英雄信物镶嵌
local BadgeItem = Drequire('game.hero.badge.HeroBadgeItemBase')
local BadgeGemItem = Drequire('game.hero.badge.HeroBadgeGemItemBase')
local Utils = Drequire('game.formationTrain.utils.Utils')
local HeroBadgeMountView = class('HeroBadgeMountView', PopupBaseView)

function HeroBadgeMountView:create()
    local view = HeroBadgeMountView.new()
    Drequire("game.hero.badge.HeroBadgeMountView_ui"):create(view, 1)
    if view:initView() then
        return view
    end
end

function HeroBadgeMountView:initView()
    self.m_badgeData = {}
    self.m_selectIdx = -1 --选中的信物之魂 从0开始
    self.m_gemList = {{}, {}, {}, {}, {}}

    self.m_tableView = Utils.createMultiColTableView({parent = self.ui.m_nodeList, owner = self})

    self:refreshView()
    return true
end

function HeroBadgeMountView:refreshView()
    -- 信物
    BadgeItem:setNormalPros({

    }, self.m_badgeData)

    --信物之魂
    BadgeGemItem:setNormalPros({

    }, {})

    --底部
    Utils.reloadData(self.m_tableView.m_tableView)
end

function HeroBadgeMountView:gridAtIndex( tab, idx )
    local dataIdx = idx+1
	if dataIdx>#self.m_gemList then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.hero.badge.HeroBadgeMountItem'):create()
	end
	cell:refreshItem(self.m_gemList[dataIdx], idx, self.m_selectIdx);
	return cell
end

function HeroBadgeMountView:numberOfCellsInTableView( tab )
    return math.ceil(#self.m_gemList/4)
end

function HeroBadgeMountView:numberOfGridsInCell( tab )
    return 4
end

function HeroBadgeMountView:gridSizeForTable( tab, idx )
    return 150, 150
end

function HeroBadgeMountView:onClickMount()
    -- 镶嵌
end

function HeroBadgeMountView:onClickDismount()
    -- 卸下
end

function HeroBadgeMountView:onClickItem(idx)
    if self.m_selectIdx == idx then
        return
    end
    if self.m_selectIdx>=0 then
        local cell = self.m_tableView:getGrideAtIndex(self.m_selectIdx)
        if cell then -- 节省效率
            cell:setSelectIdx(idx)
        end
    end
    self.m_selectIdx = idx
end

function HeroBadgeMountView:onEnter()
    gNotifierCenter:listen(Events.HeroBadgeMountSelectItem, self.onClickItem, self)
end

function HeroBadgeMountView:onExit()
    gNotifierCenter:ignoreScope(self)
end

return HeroBadgeMountView