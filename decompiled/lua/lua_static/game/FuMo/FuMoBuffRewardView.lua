
local FuMoBuffRewardView = class("FuMoBuffRewardView",
    function()
        return PopupBaseView:create()
    end
)
FuMoBuffRewardView.__index = FuMoBuffRewardView

function FuMoBuffRewardView:create(list)
    local view = FuMoBuffRewardView.new()
    Drequire("game.FuMo.FuMoBuffRewardView_ui"):create(view)
    if view:initView(list) then
        return view
    end
    return ret
end

function FuMoBuffRewardView:initView(list)
    -- dump(list,"FuMoBuffRewardView:initView+++")
    CCLoadSprite:call('doResourceByCommonIndex', 5, true)
    CCLoadSprite:call('doResourceByCommonIndex', 105, true)
    self.ui.m_titleLabel:setString(getLang("102271"))       --102271=详情
    self.ui.m_titleLabel1:setString(getLang("9200687"))     --9200687=附魔档位
    self.ui.m_titleLabel2:setString(getLang("9200293"))     --9200293=每档额外加成
    self.list = list
    self.ui:setTableViewDataSource("m_listTableView", list)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    return true
end

function FuMoBuffRewardView:cellSizeForTable(table,index)
    -- dump("FuMoBuffRewardView:cellSizeForTable+++ "..index)
    local width,height = 520,60
    if self.list and ((index+1) <= #(self.list))  then 
    	if self.list[index+1].skill_dialog then
	        local count = #(string.split(self.list[index+1].skill_dialog, '|'))
	        if count and count >= 1 then
	            height = height+(count-1)*60
	        end
	    end
    end
    return width, height
end

function FuMoBuffRewardView:onIntroButtonClick(  )
	local params = {}
    params.title = getLang("102271") --102271=详情
    -- local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    -- PopupViewController:addPopupView(view)
end

function FuMoBuffRewardView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function FuMoBuffRewardView:onEnter()
    
end

function FuMoBuffRewardView:onExit()
   
end

function FuMoBuffRewardView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function FuMoBuffRewardView:onTouchMoved(x, y)
    self.touchedInView = false
end

function FuMoBuffRewardView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onCloseButtonClick()
    end
end

return FuMoBuffRewardView

