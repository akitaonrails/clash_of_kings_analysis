--回归活动 累计登录界面
local ReturnActLoginView = class("ReturnActLoginView", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")


function ReturnActLoginView:ctor(size) 
    Drequire("game.activity.ReturnAct.ReturnActLoginView_ui"):create(self, 0,size)
    self.ctrl = require("game.activity.ReturnAct.ReturnActCtl").getInstance()
end

function ReturnActLoginView:create(size)

	local node = ReturnActLoginView.new(size)
	
	if node:initNode() then return node end
end

function ReturnActLoginView:initNode( )	
    self.ctrl:setGuidePic(2,self.ui.m_nodeGuide)
    self.ctrl:reqLoginData()
    return true
end



function ReturnActLoginView:onClickBtnBind()
    local text = self.editBox:getText()
    if text == "" then return end
     self.ui.m_btnBind:setEnabled(false)

    self.controller:reqConfirm(text)
end

function ReturnActLoginView:refreshUI()
    local data = self.ctrl.loginDays
    if  table.isNilOrEmpty(data) then
        return
    end
    self.ui:setTableViewDataSource("m_LoginTB",  data)
  
end

function ReturnActLoginView:onEnter( )
    self.ctrl:setTimeLeft(self.ui.m_lbTime)
    self.ctrl:getEvent('ReturnActLoginView_refresh'):add(self.refreshUI,self)
	registerScriptObserver(self, self.refreshUI, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function ReturnActLoginView:onExit( )
    self.ctrl:getEvent('ReturnActLoginView_refresh'):remove(self.refreshUI,self)
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
return ReturnActLoginView