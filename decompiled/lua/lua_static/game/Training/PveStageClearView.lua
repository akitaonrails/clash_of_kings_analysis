
------------------------------------------------------------------------------------------------------------
local PveStageClearView = class("PveStageClearView", 
	function() 
		return PopupBaseView:create() 
	end
)

PveStageClearView.__index = PveStageClearView

local PveController = require("game.Training.PveController")
local PveDataController = require("game.Training.PveDataController")
function PveStageClearView:create(levelIndex)
	MyPrint("-------call PveStageClearView:create -----")
	local view = PveStageClearView.new()
     Drequire("game.Training.PveStageClearView_ui"):create(view,1)
	if view:initBase(levelIndex) == true then
		return view
	end
	return nil
end

function PveStageClearView:initBase(levelIndex) 
    if self:init(true, 0) == false then
        return false    
    end
    local winSize = getWinSize()
        -- self.winSize = CCSize()
    self:setContentSize(winSize)
    self:setIsHDPanel(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 3, true)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton,getLang("105260"))
    self.ui.m_titleLabel:setString(getLang("150335"))
    self.ui.m_desLabel:setString(getLang("4502066"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("105260")) 
    return true
end

function PveStageClearView:onOkButtonClick()
    PopupViewController:call("removePopupView",self)
end


return PveStageClearView