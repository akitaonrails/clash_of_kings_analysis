local TreasureFamMonsterDetailView = class("TreasureFamMonsterDetailView",
function()
    return PopupBaseView:create()
end)

function TreasureFamMonsterDetailView:create(famId)
    local view = TreasureFamMonsterDetailView.new()
    Drequire("game.TreasureFam.TreasureFamMonsterDetailView_ui"):create(view, 0)
    if view:initView(famId) == false then
        return nil
    end
    return view
end

function TreasureFamMonsterDetailView:initView(famId)

    self.m_famId = famId
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 3, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)


    self:initTouchLayer()
    -- self:initNodeEvent()

    
    self:initList()
    self:initText()

end
function TreasureFamMonsterDetailView:initTouchLayer()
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

function TreasureFamMonsterDetailView:initText()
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
function TreasureFamMonsterDetailView:initList()
    self.scrollView = CCScrollView:create(self.ui.m_aListNode:getContentSize())
    self.scrollView:setDirection(kCCScrollViewDirectionVertical)
    self.scrollView:setPosition(cc.p(0,0))
    self.ui.m_aListNode:addChild(self.scrollView)

    self.totalH = 0
    --self.totalH = self.ui.m_aListNode:getContentSize().height
    local listWeight = self.ui.m_aListNode:getContentSize().width
    Dprint("@@ TreasureFamMonsterDetailView",self.totalH)
    local armyStr = CCCommonUtilsForLua:getPropByIdGroup("fam_diggings", self.m_famId, "fam_army")
    self.m_data = string.split(armyStr, "|")
    if self.m_data then
        local height = 0
        for i, v in ipairs(self.m_data) do
            local cell = Drequire("game.CivFortress.Barrack.CampDetailArmyCell"):create()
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
function TreasureFamMonsterDetailView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function TreasureFamMonsterDetailView:onTouchMoved(x, y)

end

function TreasureFamMonsterDetailView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

return TreasureFamMonsterDetailView