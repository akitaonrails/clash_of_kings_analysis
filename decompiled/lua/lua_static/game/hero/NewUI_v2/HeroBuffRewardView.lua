--[[
	英雄图鉴奖励列表
	2018.5.3	Awen
]]--


local HeroBuffManager = require('game.hero.NewUI_v2.HeroBuffManager')

local HeroBuffRewardView = class("HeroBuffRewardView",
    function()
        return PopupBaseView:create()
    end
)
HeroBuffRewardView.__index = HeroBuffRewardView

function HeroBuffRewardView:create(list)
    local view = HeroBuffRewardView.new()
    Drequire("game.hero.NewUI_v2.HeroBuffRewardView_ui"):create(view)
    if view:initView(list) then
        return view
    end
    return ret
end

function HeroBuffRewardView:initView(list)
    -- dump(list,"HeroBuffRewardView:initView+++")
    CCLoadSprite:call('doResourceByCommonIndex', 5, true)
    CCLoadSprite:call('doResourceByCommonIndex', 105, true)
    self.ui.m_titleLabel:setString(getLang("102271"))       --102271=详情
    self.ui.m_titleLabel1:setString(getLang("9200292"))     --9200292=积分档位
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

function HeroBuffRewardView:cellSizeForTable(table,index)
    -- dump("HeroBuffRewardView:cellSizeForTable+++ "..index)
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

function HeroBuffRewardView:onIntroButtonClick(  )
	local params = {}
    params.title = getLang("102271") --102271=详情
    
    local k1 = HeroBuffManager.kStar and HeroBuffManager.kStar[1] or 1
    local k2 = HeroBuffManager.kStar and HeroBuffManager.kStar[2] or 1
    local k3 = HeroBuffManager.kStar and HeroBuffManager.kStar[3] or 1
    local k4 = HeroBuffManager.kStar and HeroBuffManager.kStar[4] or 1
    local k5 = HeroBuffManager.kStar and HeroBuffManager.kStar[5] or 1
    local k6 = HeroBuffManager.k3 or 1
    --9200631=-成功招募英雄以后，会获得一定英雄积分，从而激活额外属性\n-英雄积分=星级系数*英雄等级\n-星级系数：1/2/3/4/5星分别为{0}\n-单英雄等级最高计算到{1}级，超过该等级的部分将不计入积分
    params.info = getLang("9200631", k1..'/'..k2..'/'..k3..'/'..k4..'/'..k5, k6)
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function HeroBuffRewardView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function HeroBuffRewardView:onEnter()
    
end

function HeroBuffRewardView:onExit()
   
end

function HeroBuffRewardView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function HeroBuffRewardView:onTouchMoved(x, y)
    self.touchedInView = false
end

function HeroBuffRewardView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onCloseButtonClick()
    end
end

return HeroBuffRewardView

