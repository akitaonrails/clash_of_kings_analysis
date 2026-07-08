local ProtoTestView = class('ProtoTestView', PopupBaseView)

function ProtoTestView:ctor()
    local viewSize = nil
    utils.getExtendClass( 'Template_ui' ):create(self,'protobuftest.ccbi',0,viewSize,true,{'onSendClick'})
    self:initView()
end

function ProtoTestView:onEnter()
    UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString("Protobuffer Test")
end

function ProtoTestView:onExit()
end

function ProtoTestView:onCleanup()
    require("game.controller.ProbufferMgr").getInstance():getRespEvent():remove(self.onProtoResp,self)
end

function ProtoTestView:closeSelf(  )
    PopupViewController:call('removePopupView', self)
end

function ProtoTestView:initView()
    local inputNumber = utils.getExtendClass("inputNumber"):create({1,10000000})
    self.ui.m_msgIdNode:addChild(inputNumber)
    self.m_inputNumber = inputNumber
    inputNumber.m_barNode:setVisible(false)
    inputNumber.m_addBtn:setVisible(false)
    inputNumber.m_addBtn:setEnabled(false)
    inputNumber.m_controlSlider:addHandleOfControlEvent(function (  )
        
    end, 256)

    inputNumber.onAddClick = function() end
    inputNumber.onSubClick = function() end

    local btns = {
		{self.ui.m_sendBtn,getLang("105302") },
	}

	for i,v in ipairs(btns) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
    end
    
    local staticTextArr = {
		{self.ui.m_msgId,"commandId:" },
		{self.ui.m_msgName,"message name:" },
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
    end
    
    self.ui.m_respText:setDimensions(600, 200)
    require("game.controller.ProbufferMgr").getInstance():getRespEvent():add(self.onProtoResp,self)
end

function ProtoTestView:onSendClick( pSender )
    if utils.delayClickBtn(pSender) then
        return
    end

    local respText = self.ui.m_respText
    respText:setString("")
    

    local content_text = self.ui.m_reqEditBox:getText()
    if string.isNilOrEmpty(content_text) then
        return
    end

    local msg_content = utils.jsonDecode(content_text)
    if table.isNilOrEmpty(msg_content) then
        return
    end

    local msgId = self.m_inputNumber:getNumber()
    if msgId % 2 == 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", "msgId odd pls.")
        return
    end

    local msgName = self.ui.m_msgnameEditBox:getText()
    if string.isNilOrEmpty(msgName) then
        CCCommonUtilsForLua:call("flyHint", "", "", "sepcify msgName pls.")
        return
    end

    require("game.controller.ProbufferMgr").getInstance():requestServerWithPb(msg_content,msgName,msgId)
end

function ProtoTestView:onProtoResp( from,msgup,msgdown,tbl )
    local state = tbl.state
    tbl.state = state
    local tbl_str = utils.lua_to_json(tbl)
    local respText = self.ui.m_respText
    respText:setString(tbl_str)
end

return ProtoTestView