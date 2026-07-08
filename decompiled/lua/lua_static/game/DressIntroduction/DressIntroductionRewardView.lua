
local DressIntroductionRewardView = class("DressIntroductionRewardView",
    function()
        return PopupBaseView:create()
    end
)
DressIntroductionRewardView.__index = DressIntroductionRewardView

local function addTestColor(node, color)
    if not color then
     color = 127
    end
    local size = node:getContentSize()
    local layer = cc.LayerColor:create(cc.c4b(color, color, color, 127), size.width, size.height)
    node:addChild(layer, -1)
end

function DressIntroductionRewardView:create(params)
    dump("DressIntroductionRewardView:create+++")
    local view = DressIntroductionRewardView.new()
    Drequire("game.DressIntroduction.DressIntroductionRewardView_ui"):create(view)
    if view:initView(params) then
        return view
    end
    return ret
end

function DressIntroductionRewardView:initView(params)
    dump(params,"DressIntroductionRewardView:initView+++")
    self.ui.m_titleLabel:setString(getLang("102271"))       --102271=详情
    self.ui.m_titleLabel1:setString(getLang("9200292"))     --9200292=积分档位
    self.ui.m_titleLabel2:setString(getLang("9200293"))     --9200293=每档额外加成
    CCLoadSprite:call('doResourceByCommonIndex', 5, true)
    CCLoadSprite:call('doResourceByCommonIndex', 105, true)
    local allDressBufs = {}
    for k,v in pairs(DressIntroductionController.allDressBufs) do
        if k ~= 0 then 
            allDressBufs[#allDressBufs+1] = v
        end
    end
    dump(allDressBufs, "allDressBufs3+++")
    self.allDressBufs = allDressBufs
    self.ui:setTableViewDataSource("m_listTableView", allDressBufs)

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

function DressIntroductionRewardView:cellSizeForTable(table,index)
    -- dump("DressIntroductionRewardView:cellSizeForTable+++ "..index)
    local width,height = 520,60
    if self.allDressBufs and ((index+1) <= #(self.allDressBufs))  then 
        local count = #(self.allDressBufs[index+1])
        if count and count >= 1 then
            height = height+(count-1)*60
        end
    end
    return width, height
end

function DressIntroductionRewardView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function DressIntroductionRewardView:onEnter()
    
end

function DressIntroductionRewardView:onExit()
   
end

function DressIntroductionRewardView:onTouchBegan(x, y)
    -- dump("DressIntroductionRewardView:onTouchBegan+++")
    self.touchedInView = true
    return true
end

function DressIntroductionRewardView:onTouchMoved(x, y)
    -- dump("DressIntroductionRewardView:onTouchMoved+++")
    self.touchedInView = false
end

function DressIntroductionRewardView:onTouchEnded(x, y)
    -- dump("DressIntroductionRewardView:onTouchEnded+++")
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onCloseButtonClick()
    end
end

return DressIntroductionRewardView

