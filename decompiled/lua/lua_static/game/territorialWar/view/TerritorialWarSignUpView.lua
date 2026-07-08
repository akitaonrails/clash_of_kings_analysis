--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          联盟报名界面                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarSignUpView = class("TerritorialWarSignUpView.lua", function() 
	return PopupBaseView:create() 
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpView:create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
    local view = TerritorialWarSignUpView.new()
	Drequire("game.territorialWar.view.TerritorialWarSignUpView_ui"):create(view, 0)
	view:initView(data)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpView:initView(data)
	self.data = data
    self.ui:setTableViewDataSource("m_timeList", data)

	self.ui.m_timeTips:setString(getLang("9711105")) --9711105=请注意，报名时间为系统时间。

	self.state = TerritorialWarController.getInstance():getWarState()

	if self.state == 1 then 
		self.ui.m_changeBtn:setVisible(true)
		if self:hasSelect() then 
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_changeBtn, getLang("52525342")) --52525342=更改
		else
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_changeBtn, getLang("52525341")) --52525341=确定
		end
		TerritorialWarController.getInstance().willSelectChangeToTimeId = self.selectedId
		self:refreshSignUpSelectData()
	end
	if self.state == 2 then 
		self.ui.m_changeBtn:setVisible(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_changeBtn, getLang("52525342")) --52525342=更改
	end
end

 --[[********************************************************************************************
 * hasSelect -- 判断当前是否已经存在以选择的报名时段                                                  *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpView:hasSelect()
	for _, v in pairs(self.data) do
		if v.selected then 
			self.selectedId = v.id
			return true 
		end 
	end
	return false
end

 --[[********************************************************************************************
 * onCloseButtonClick -- 关闭界面                                                                *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpView:onCloseButtonClick()
    self:call("closeSelf")
end

 --[[********************************************************************************************
 * onButtonClick -- 报名更改按钮点击 响应函数                                                       *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpView:onButtonClick()
	local rel = TerritorialWarController.getInstance():canSignUpWar()
    if rel == 0 then 
        --可以报名
		dump(TerritorialWarController.getInstance().willSelectChangeToTimeId)
		TerritorialWarController.getInstance():reqSignUp(TerritorialWarController.getInstance().willSelectChangeToTimeId)
        return
    end

    local str = ""
    if rel == 1 then str = getLang("111138")   end --111138=您没有联盟，快去加入联盟吧！
    if rel == 2 then str = getLang("52525356") end --52525356=仅盟主可报名
    if rel == 3 then str = getLang("52525357") end --52525357=仅盟主和R4成员可报名
    if rel == 4 then str = getLang("52525356") end --52525356=仅盟主可报名
    CCCommonUtilsForLua:call("flyHint", "", "", str)
end

 --[[********************************************************************************************
 * updateData -- 更新报名数据                                                                    *
 *               MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGEED 事件消息回调                     *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpView:updateData()
	dump(TerritorialWarController.getInstance():getSignUpData())
	self:initView(TerritorialWarController.getInstance():getSignUpData())
end

 --[[********************************************************************************************
 * refreshSignUpSelectData -- 刷新报名选择按钮                                                    *
 *                            MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGEING 事件消息回调       *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpView:refreshSignUpSelectData()
	self.state = TerritorialWarController.getInstance():getWarState()
	if self.state == 1 then 
		if self:hasSelect() then 
			self.ui.m_changeBtn:setEnabled(TerritorialWarController.getInstance().willSelectChangeToTimeId~=self.selectedId)
		end
	end
end

 --[[********************************************************************************************
 * onEnter -- onEnter生命周期                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpView:onEnter()
	registerScriptObserver(self, self.refreshSignUpSelectData, "MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGEING")
	registerScriptObserver(self, self.updateData, "MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGEED")
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpView:onExit()
    unregisterScriptObserver(self, "MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGEED")
    unregisterScriptObserver(self, "MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGEING")
end

return TerritorialWarSignUpView