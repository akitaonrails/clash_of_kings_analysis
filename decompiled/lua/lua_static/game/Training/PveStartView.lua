
local PveStartView = class("PveStartView", 
	function() 
		return PopupBaseView:create() 
	end
)

PveStartView.__index = PveStartView

function PveStartView:create()
	MyPrint("-------call TrainingListView:create -----")
	local view = PveStartView.new()
	require("game.Training.PveStartView_ui"):create(view,1)
	if view:initBase() == true then
		return view
	end
	return nil
end

function PveStartView:initBase()
	-- self:setIsHDPanel(true)
	-- local proxy = cc.CCBProxy:create()
 --    local ccbiURL = ""
 --    ccbiURL = "ccbi/HeroPveStartView.ccbi"

 --    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
 --    if nodeccb == nil then
 --        return false
 --    end
 
	self:setIsHDPanel(true)
 	if self:init(true, 0) == false then
    	return false	
	end
    MyPrint("PveStartView:initBase")
    self.ui.m_titleTxt:setString(getLang("164836")) 

    --m_Base1-5
    return true
end


return PveStartView