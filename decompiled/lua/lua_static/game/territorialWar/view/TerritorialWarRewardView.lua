--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          奖励预览界面                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarRewardView = class("TerritorialWarRewardView", function() 
    return PopupBaseView:create() 
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarRewardView:create(data)
    local view = TerritorialWarRewardView.new()
	Drequire("game.territorialWar.view.TerritorialWarRewardView_ui"):create(view, 1)
	view:initView(data)
	return view
end

--[[********************************************************************************************
* initView -- 初始化试图                                                                        *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarRewardView:initView(data)
    self.data = data

    self.ui.m_title:setString(getLang("52525336")) --52525336=奖励
    local cellSizeForTable = function(tab, idx)
        return self:cellSizeForTable(tab, idx)
    end
    self.ui.m_rewardList:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.ui:setTableViewDataSource("m_rewardList", self.data)
end

--[[********************************************************************************************
* cellSizeForTable -- tabelView 绑定                                                           *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarRewardView:cellSizeForTable(view, idx)
    -- dump(idx)
    if self.data[idx+1].open then 
        return 500, 400
    end
    return 500, 70
end

--[[********************************************************************************************
* reloadTabelView -- 刷新 tabelView                                                            *
*                    MSG_TERRITORIALWAR_REWARD_HEIGHT_CHANGE 消息回调                           *
*                    根据cell 的展开 折叠 状态，刷新列表，因高度变化                                 *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarRewardView:reloadTabelView()
    for _, v in pairs(self.data) do
        if v.needopen then 
            v.open = true
        else
            v.open = false
        end
        v.needopen = nil
    end

    self.ui.m_rewardList:reloadData()
end

 --[[********************************************************************************************
 * onEnter -- onEnter生命周期                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarRewardView:onEnter()
    registerScriptObserver(self, self.reloadTabelView, "MSG_TERRITORIALWAR_REWARD_HEIGHT_CHANGE")
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarRewardView:onExit()
    unregisterScriptObserver(self, "MSG_TERRITORIALWAR_REWARD_HEIGHT_CHANGE")
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

 --[[********************************************************************************************
 * onCloseButtonClick -- 关闭界面                                                                *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarRewardView:onCloseButtonClick()
    self:call("closeSelf")
end

return TerritorialWarRewardView