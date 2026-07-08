local DHBossSelectConfirmNode = class("DHBossSelectConfirmNode", PopupBaseView)

local default_ccb_ui = "game.activity.DunHuangBoss.DHBossSelectConfirmNode_ui"

function DHBossSelectConfirmNode:ctor(viewSize)
    Drequire(default_ccb_ui):create(self,0,viewSize)
end

function DHBossSelectConfirmNode:create(viewSize)
    local view = DHBossSelectConfirmNode.new(viewSize)
    
    view:initView()
    return view
end
function DHBossSelectConfirmNode:initView()

   self.controller = require("game.activity.DunHuangBoss.DHBossController").getInstance()

   local  changeNum =  getLang("52571032",  tonumber(self.controller.bossdata.maxChooseNum)-tonumber(self.controller.bossdata.curChooseNum))  
   self.ui.m_pLabelNum:setString(changeNum)

   if tonumber(self.controller.bossdata.curChooseNum)  == tonumber(self.controller.bossdata.maxChooseNum) then
    -- body
     self.ui.m_btnOK:setEnabled(false)
   else 
     self.ui.m_btnOK:setEnabled(true)
   end
end

function DHBossSelectConfirmNode:setCkilckFun(okCallBack,CancelCallBack)
    -- body
    self.okCallBack = okCallBack
    self.CancelCallBack = CancelCallBack
end


function DHBossSelectConfirmNode:onClickOk() --转换阵营
    

    local text = getLang("52571030")
    local function callBack(  )
        if self.okCallBack then
            -- body
            Dprint("okCallBack")
            self.okCallBack()
        end
    end
    YesNoDialog:call("showYesNoFun",text, cc.CallFunc:create(callBack), getLang("confirm"), nil, getLang("cancel_btn_label"))
	PopupViewController:call("removePopupView", self)
end


function DHBossSelectConfirmNode:onClickCancel() --转换阵营
    
    if self.CancelCallBack then
        -- body
        self.CancelCallBack()
    end
	PopupViewController:call("removePopupView", self)
end

return DHBossSelectConfirmNode