---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 联盟任务视图类Cell
---------------------------------------------------------------------------------------------
local PveTaskAchievementCell = class("PveTaskAchievementCell", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskAchievementCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveTaskDailyCell.ccbi",0,viewSize,true,{
        'onClickGet'
    })
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveTaskAchievementCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    local curNum = atoi(info.num) < atoi(info.maxNum) and info.num or info.maxNum
    self.ui.m_proTxt:setString(curNum .. '/' .. info.maxNum)
    self.ui.m_resultTxtDes:setString(getLang(info.taskDialog, info.maxNum))

    -- 9461628=前往
    -- 9461629=领取
    -- 9461630=已领取
    self.ui.m_redDot:setVisible(false)
    if info.state == '2' then
        self.ui.m_btnGet:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang("9461630"))
    elseif info.state == '1' then
        self.ui.m_btnGet:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang("9461629"))
        self.ui.m_redDot:setVisible(true)
    else
        self.ui.m_btnGet:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang("9461628"))
    end

    local rwd = GlobalData:call("getCachedRewardData", info.reward)
    local rwdData = arrayToLuaTable(rwd)
    if #rwdData == 0 then
        return
    end
    if atoi(info.exp) > 0 then
        table.insert(rwdData, 1, {
            type = RewardTypeConfig.R_GOODS,
            value = {
                itemId = '36012557',
                num = info.exp,
            }
        })
    end
    self.ui.m_iconNode:removeAllChildren()
    local n1 = utils.getMultiRewardNode(rwdData, { 450, "icon_kuang.png", 60, 100, 1, {cc.c3b(255, 255, 255), 18}, 6})
    self.ui.m_iconNode:addChild(n1)
end
---------------------------------------------------------------------------------------------
-- onClickGet -- 点击领取按钮
---------------------------------------------------------------------------------------------
function PveTaskAchievementCell:onClickGet()
    if self.m_info.state == '1' then
        PveTaskMgr.getInstance():getTaskCommod():reqPveTaskReward(3, self.m_info.taskId)
    else
        PopupViewController:call("removeAllPopupView")
        CCCommonUtilsForLua.jumpToTarget(self.m_info.goType, self.m_info.goItemId)
    end
end
return PveTaskAchievementCell
