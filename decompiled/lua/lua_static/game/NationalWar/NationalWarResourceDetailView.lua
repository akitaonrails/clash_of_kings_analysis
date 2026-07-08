local NationalWarResourceDetailView = class("NationalWarResourceDetailView",
function()
    return PopupBaseView:create()
end)

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

function NationalWarResourceDetailView:create(info)
    local view = NationalWarResourceDetailView.new()
    Drequire("game.NationalWar.NationalWarResourceDetailView_ui"):create(view, 0)
    if view:initView(info) == false then
        return nil
    end
    return view
end

function NationalWarResourceDetailView:initView(info)
    self.info = info
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 3, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
        CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
    end

    self:initTouchLayer()
    self:initNodeEvent()

    self:initConfig()
    self:initText()
    self:initList()
end

function NationalWarResourceDetailView:initList()
    self.scrollView = CCScrollView:create(self.ui.m_aListNode:getContentSize())
    self.scrollView:setDirection(kCCScrollViewDirectionVertical)
    self.scrollView:setPosition(cc.p(0,0))
    self.ui.m_aListNode:addChild(self.scrollView)

    self.totalH = 0
    local listWeight = self.ui.m_aListNode:getContentSize().width
    Dprint("@@ NationalWarResourceDetailView",self.totalH)

    if self.m_data then
        local height = 0
        for i, v in ipairs(self.m_data) do
            local cell = Drequire("game.NationalWar.NationalWarResourceDetailArmyCell"):create()
            self.scrollView:addChild(cell)

            height = cell:getContentSize().height
            local x = 0
            if i % 2 == 0 then
                x = cell:getContentSize().width
            end
            local y =  math.floor((#self.m_data - i) / 2) + #self.m_data % 2
            y = y * height

            cell:setPosition(cc.p(x,y))
            cell:setData(v)
        end
        self.totalH = self.totalH + (math.floor(#self.m_data / 2) + #self.m_data % 2) * height
    end

    self.scrollView:setContentSize(cc.size(self.ui.m_aListNode:getContentSize().width,self.totalH));
    self.scrollView:setContentOffset(ccp(0, self.ui.m_aListNode:getContentSize().height - self.totalH));
end

function NationalWarResourceDetailView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end


function NationalWarResourceDetailView:onEnter()
    
end

function NationalWarResourceDetailView:onExit()
    
end

function NationalWarResourceDetailView:initConfig()
    self.id = self.info.configId
    local useTable = nwCtl:replaceStringBySeaType("ek_resource_base")
    self.npc = CCCommonUtilsForLua:getPropByIdGroup(useTable,self.id, "npc")
    self.name = CCCommonUtilsForLua:getPropByIdGroup(useTable,self.id, "name")
    self.m_data =  string.split(self.npc,"|")
end

function NationalWarResourceDetailView:initText()
    self.ui.m_titleLabel:setString(getLang("101528"))   -- 101528=守军详情
    self.ui.m_allLabel:setString(getLang("108715"))     -- 108715=防守部队

    local armyNum = 0
    if self.m_data then
        for i, v in ipairs(self.m_data) do
            local num =  string.split(v,";")
            if #num >= 2 then
                armyNum = armyNum + tonumber(num[2])
            end
        end
    end
    self.ui.m_allLabel:setString(getLang("108715") .. "  " .. armyNum)     -- 108715=防守部队

end

function NationalWarResourceDetailView:initTouchLayer()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end

    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
end

function NationalWarResourceDetailView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function NationalWarResourceDetailView:onTouchMoved(x, y)

end

function NationalWarResourceDetailView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        PopupViewController:call("getInstance"):call("goBackPopupView")
    end
end

return NationalWarResourceDetailView