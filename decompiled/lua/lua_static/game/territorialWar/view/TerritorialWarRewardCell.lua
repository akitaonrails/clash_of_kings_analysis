--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          奖励预览界面 Cell                                    *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarRewardCell = class("TerritorialWarRewardCell", function ()
	return cc.Layer:create()
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarRewardCell:create(ui)
	local view = TerritorialWarRewardCell.new()
	Drequire("game.territorialWar.view.TerritorialWarRewardCell_ui"):create(view, 0)
	view:initView()
	return view
end

--[[********************************************************************************************
* initView -- 初始化试图                                                                        *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarRewardCell:initView()
    self.ui.m_v:setString(getLang("52525338")) --52525338=胜利
    self.ui.m_f:setString(getLang("52525339")) --52525339=失败
end

 --[[********************************************************************************************
 * refreshCell -- 刷新数据                                                                       *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarRewardCell:refreshCell(info, idx)
    self.data = info
    -- dump(self.data)
    self.ui.m_des:setString(getLang("52525415", self.data.minScore)) -- 52525415=勇士积分达到{0}分
    self.ui.m_des2:setString(getLang("52525415", self.data.minScore))

    self:justUpdateRewardIcon()

    local rewardsv = arrayToLuaTable(GlobalData:call("getCachedRewardData", self.data.rewardidV))
    local rewardsf = arrayToLuaTable(GlobalData:call("getCachedRewardData", self.data.rewardidF))

    if table.isNilOrEmpty(rewardsv) then   
        registerScriptObserver(self, self.justUpdateRewardIcon, MSG_GET_REWARD_DETAIL_BACK)
        GlobalData:call("shared"):call("requestRewardData", self.data.rewardidV)
    end
    if table.isNilOrEmpty(rewardsf) then
        registerScriptObserver(self, self.justUpdateRewardIcon, MSG_GET_REWARD_DETAIL_BACK)
        GlobalData:call("shared"):call("requestRewardData", self.data.rewardidF)
    end

    self:swtichOpen()
end

 --[[********************************************************************************************
 * justUpdateRewardIcon -- 获取 reward 信息                                                      *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarRewardCell:justUpdateRewardIcon()
    local  rewardsv = arrayToLuaTable(GlobalData:call("getCachedRewardData", self.data.rewardidV))
    local  rewardsf = arrayToLuaTable(GlobalData:call("getCachedRewardData", self.data.rewardidF))

    local getok = false
    if not table.isNilOrEmpty(rewardsv) then
        getok = true
        self.ui:setTableViewDataSource("m_victoryRewardList", rewardsv)
    end
    if not table.isNilOrEmpty(rewardsf) then
        self.ui:setTableViewDataSource("m_loseRewardList", rewardsf)
        if getok then 
            unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
        end
    end
end

 --[[********************************************************************************************
 * swtichOpen -- 切换open 状态，更新自身布局高                                                      *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarRewardCell:swtichOpen()
    self.ui.m_allshow:setVisible( self.data.open )
    self.ui.m_titleContent:setVisible( not self.data.open )

    if self.data.open then 
        self:setContentSize(cc.size(500, 70))
    else
        self:setContentSize(cc.size(500, 400))
    end
end

 --[[********************************************************************************************
 * onOpenStatusBtnClick -- 展开                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarRewardCell:onOpenStatusBtnClick()
    self.data.needopen = false
    CCSafeNotificationCenter:postNotification("MSG_TERRITORIALWAR_REWARD_HEIGHT_CHANGE")
end

 --[[********************************************************************************************
 * onOpenStatusBtnClick -- 折叠                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarRewardCell:onCloseStatusBtnClick()
    self.data.needopen = true
    CCSafeNotificationCenter:postNotification("MSG_TERRITORIALWAR_REWARD_HEIGHT_CHANGE")
end

return TerritorialWarRewardCell