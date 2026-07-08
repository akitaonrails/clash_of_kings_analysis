---新服助力 认证码界面
local RebateAreaConfirmView = class("RebateAreaConfirmView", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")


function RebateAreaConfirmView:ctor(createView,ctl) 
    self.controller = ctl
   
    CCLoadSprite:call("loadDynamicResourceByName", "king_return_face1")
    Drequire("game.activity.toNewServer.RebateArea.RebateAreaConfirmView_ui"):create(self, 0,createView)
end

function RebateAreaConfirmView:create(createView,ctl)

	local node = RebateAreaConfirmView.new(createView,ctl)
	
	if node:initNode() then return node end
end

function RebateAreaConfirmView:initNode( )	
	--editBox
    if self.ui.m_editNode then
        self:createEditBox(self.ui.m_editNode)
    end
    self.controller:reqNewServerData()
    return true
end


function RebateAreaConfirmView:createEditBox(parent)
    --文本框
    local img = CCLoadSprite:call("createScale9Sprite",  "frame_text2.png")  
    img:setAnchorPoint(0.5, 0.5)
    self.editBox = cc.EditBox:create(parent:getContentSize(), img)  --输入框尺寸，背景图片
    self.editBox:setPosition(parent:getContentSize().width / 2,parent:getContentSize().height / 2)
    self.editBox:setAnchorPoint(cc.p(0.5,0.5))
    self.editBox:setMaxLength(200)
    self.editBox:setFontSize(tonumber(22))
    self.editBox:setFontColor(cc.c3b(255,255,255))
    self.editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    self.editBox:setPlaceHolder(getLang("45005692"))
  
    local function editCB (strEventName,pSender)
 
    end

    self.editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
    parent:addChild(self.editBox)
end


function RebateAreaConfirmView:getRewardBack(ref)
    if ref and ref:getCString() ~= self.rewardId then
        return
    end
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData",self.rewardId)
    else
        local rewardData = arrayToLuaTable(reward)
        self.ui:setTableViewDataSource("m_listTableView", rewardData)
        self.ui.m_listTableView:setTouchEnabled(#rewardData > 5)
    end
end
function RebateAreaConfirmView:onClickBtnBind()
    local text = self.editBox:getText()
    if text == "" then return end
     self.ui.m_btnBind:setEnabled(false)

    self.controller:reqConfirm(text)
end

function RebateAreaConfirmView:refreshUI()
    -- body
      --奖励数据
    self.rewardId = self.controller.confirmRewardId
    self:getRewardBack()
    self.editBox:setTouchEnabled(self.controller.isBind == false)
   
    self.ui.m_lbBind:setVisible(self.controller.isBind == true)
  
    if self.controller.isBind then
        self.editBox:setText("")
        self.editBox:setPlaceHolder("")
    end
   
    self.ui.m_btnBind:setEnabled(not self.controller.isBind)
   
end

function RebateAreaConfirmView:onEnter( )
    registerScriptObserver(self, self.refreshUI, "RebateNewServer_refresh")
	registerScriptObserver(self, self.refreshUI, "RebateAreaConfirmView_refresh")
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end

function RebateAreaConfirmView:onExit( )
    unregisterScriptObserver(self, "RebateNewServer_refresh")
    unregisterScriptObserver(self, "RebateAreaConfirmView_refresh")
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end
return RebateAreaConfirmView