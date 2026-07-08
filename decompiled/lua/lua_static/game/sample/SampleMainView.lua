--@author:MM
--@author:2017.03.01

--#pre
local Drequire = Drequire
local Dprint = Dprint

--#class
local SampleMainView = class("SampleMainView", function() return PopupBaseView:create() end)

--#field

--#function
function SampleMainView:create()
	local view = SampleMainView.new()
	Drequire("untitled.AASample_ui"):create(view, 0) --0=有导航栏？1=无导航栏？其他我也唔知。
    ret:initView()
	return ret
end

function SampleMainView:initView()
    -- self.ui.m_pEditBox18:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC);
    -- self.ui.m_pEditBox18:setText("0");
    -- self.ui.m_pEditBox18:setMaxLength(30);
    -- self.ui.m_pEditBox18:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE);
    -- self.ui.m_pEditBox18:setPosition(ccp(editSize.width/2, editSize.height/2));
    -- self.ui.m_pEditBox18:setFontColor(cc.c3b(255, 255, 255))
end

function SampleMainView:onWorldClick(pSender, event)
	--
end

return SampleMainView

