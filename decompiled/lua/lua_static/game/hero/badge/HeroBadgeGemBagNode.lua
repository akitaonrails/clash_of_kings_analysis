-- @Author: yanwei
-- @Date: 2021-03-25 17:14:40
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-25 17:14:40
-- 信物之魂背包
local Utils = Drequire('game.formationTrain.utils.Utils')
local HeroBadgeGemBagNode = class('HeroBadgeGemBagNode', cc.Node)
function HeroBadgeGemBagNode:create(conSize)
    local view = HeroBadgeGemBagNode.new()
    CCBLoadFile('HeroBadgeGemBagNode', view, conSize)
    if view:initView() then
        return view
    end
end

function HeroBadgeGemBagNode:initView()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_gemData = {{}, {}, {}, {}, {}}
    self.m_tableView = Utils.createMultiColTableView({parent = self.m_nodeList, owner = self})

    self:refreshView()
    return true
end

function HeroBadgeGemBagNode:refreshView()
    -- 刷新界面
    Utils.reloadData(self.m_tableView.m_tableView)
end

function HeroBadgeGemBagNode:gridAtIndex(tab, idx)
	-- 处理每一个gride
	local dataIdx = idx+1
	if dataIdx>#self.m_gemData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.hero.badge.HeroBadgeGemBagCell'):create()
	end
	cell:refreshCell(self.m_gemData[dataIdx], idx);
	return cell
end

function HeroBadgeGemBagNode:numberOfCellsInTableView(tab)
	-- 一共多少cell
	return math.ceil(#self.m_gemData/4)
end

function HeroBadgeGemBagNode:numberOfGridsInCell(tab)
	-- 一个cell有几个grade
	return 4
end

function HeroBadgeGemBagNode:gridSizeForTable(tab, idx)
	-- 每个grade的size
	return 160, 100
end

function HeroBadgeGemBagNode:onClickBtnInfo()
    -- 详情
end

function HeroBadgeGemBagNode:onClickBack()
    -- 退阶
end

function HeroBadgeGemBagNode:onClickAuction()
    -- 交易
end

function HeroBadgeGemBagNode:onClickRefine()
    -- 淬炼
end

function HeroBadgeGemBagNode:onEnter()
    
end

function HeroBadgeGemBagNode:onExit()
    
end

return HeroBadgeGemBagNode