--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        回归服 列表cell                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerInviteCell = class("BackServerInviteCell",
function()
    return cc.Layer:create()
end
)

 --[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteCell:create(idx)
	local cell = BackServerInviteCell.new()
	Drequire("game.activity.backserver.invite.BackServerInviteCell_ui"):create(cell)
	return cell
end

 --[[********************************************************************************************
 * refreshCell -- 刷新数据                                                                       *
 *                                                                                             *
 *  id 不重复即可，根据id排序，小的放上面                                                           *
 *  title 标题文本dialog                                                                         *
 *  type 1表示显示奖励物品，2表示显示图标+点击描述                                                   *
 *  rewardid type为1 时，显示的奖励id                                                            *
 *  icons type为2时，显示的图标+点击描述，一组图标+描述 为 adsfds.png;23412412 用分号分割，
 *                                          前面为图片名称，后面为点击后描述dialog，不同组用 竖线分割   *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteCell:refreshCell(info, idx)
    if info.type == "1" then 
        self:drawType1(info)
    end
    if info.type == "2" then 
        self:drawType2(info)
    end
end

 --[[********************************************************************************************
 * drawType1 -- 绘制类型1元素                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteCell:drawType1(info)
    self.ui.m_type1Node:setVisible(true)
    self.ui.m_type2Node:setVisible(false)
    self.ui.m_type1Title:setString( getLang(info.title) )

    self.rewardId = info.rewardid
    if not self.rewardId or self.rewardId == "" then return end

    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if self.rewardId and self.rewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
                local rewardData = arrayToLuaTable(reward)
		        if not table.isNilOrEmpty(rewardData) then
                    self.ui:setTableViewDataSource("m_type1List",rewardData)
                end
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rewardData = arrayToLuaTable(reward)
		if not table.isNilOrEmpty(rewardData) then
            self.ui:setTableViewDataSource("m_type1List",rewardData)
        end
    end
end

 --[[********************************************************************************************
 * drawType2 -- 绘制类型2元素                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteCell:drawType2(info)
    self.ui.m_type1Node:setVisible(false)
    self.ui.m_type2Node:setVisible(true)
    self.ui.m_type2Title:setString( getLang(info.title) )

    if not info.icons or info.icons == "" then return end

    local data = string.split(info.icons, "|")
    self.ui:setTableViewDataSource("m_type2List", data)
end

function BackServerInviteCell:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

return BackServerInviteCell