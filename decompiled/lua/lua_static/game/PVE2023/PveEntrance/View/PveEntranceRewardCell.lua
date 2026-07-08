---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 局外奖励Cell
---------------------------------------------------------------------------------------------
local PveEntranceRewardCell = class("PveEntranceRewardCell", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEntranceRewardCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveEntranceRewardCell.ccbi",0,viewSize,true,{
        'onBtnGet'
    })
    self.m_pveEntranceMgr = PveEntranceMgr.getInstance()
    self.m_commond = self.m_pveEntranceMgr:getEntranceCommod()
    self.m_query = self.m_pveEntranceMgr:getEntranceQuery()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang('52630794'))
    self.ui.m_getTxt:setVisible(false)
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveEntranceRewardCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    local task = info.task

    if info.showReward then
        self.ui.m_arrowRightSpr:setRotation(90)
        self.ui.m_itemBase:setPositionY(116)
        local rwd = GlobalData:call("getCachedRewardData", task.reward)
        local rwdData = arrayToLuaTable(rwd)
        if #rwdData == 0 then
            return
        end
        self.ui.m_iconNode:removeAllChildren()
        local n1 = utils.getMultiRewardNode(rwdData, { 580, "icon_kuang.png", 70, 100, 1, {cc.c3b(255, 255, 255), 18}, 6})
        self.ui.m_iconNode:addChild(n1)
        local curProcess = atoi(task.progress) >= atoi(task.targetNum) and task.targetNum or task.progress
        local contain = atoi(task.contain)
        local txt = string.join('', getLang(task.taskDialog, task.targetNum, contain), '(', curProcess, '/', task.targetNum, ')')
        if atoi(task.progress) <= 0 then
            txt = string.join('', getLang(task.taskDialog, task.targetNum, contain))
        end
        self.ui.m_condLbl:setString(txt)
        if task.isReceive == '1' then
            self.ui.m_getTxt:setVisible(true)
            self.ui.m_btnGet:setVisible(false)
            self.ui.m_getTxt:setString(getLang('52630793'))
        else
            self.ui.m_getTxt:setVisible(false)
            self.ui.m_btnGet:setVisible(true)    
            self.ui.m_btnGet:setEnabled(atoi(task.progress) >= atoi(task.targetNum))       
        end
    else
        self.ui.m_itemBase:setPositionY(0)
        self.ui.m_arrowRightSpr:setRotation(0)
    end
end
---------------------------------------------------------------------------------------------
-- onBtnShow -- 展示、隐藏奖励
---------------------------------------------------------------------------------------------
function PveEntranceRewardCell:onBtnShow()
    local luaIdx = self.m_idx + 1
    self.m_info.parentViewIns:resetCellShowDetail(luaIdx, not self.m_info.showReward)
end
---------------------------------------------------------------------------------------------
-- onBtnGet -- 获取奖励
---------------------------------------------------------------------------------------------
function PveEntranceRewardCell:onBtnGet()
    self.m_commond:reqSeasonTaskReceive(self.m_info.task.id)
end
return PveEntranceRewardCell

