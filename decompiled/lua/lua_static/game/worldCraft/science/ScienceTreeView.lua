local ScienceTreeView = class("ScienceTreeView", PopupBaseView)

function ScienceTreeView:create(tab)
    local view = ScienceTreeView.new(tab)
    Drequire("game.worldCraft.science.ScienceTreeView_ui"):create(view, 1)
    if view:initView() then return view end
end

function ScienceTreeView:ctor(tab)
    self.tab = tab
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
end

function ScienceTreeView:initView()
    CCLoadSprite:doResourceByCommonIndex(5, true)
    
    self.viewSize = self.ui.m_infoList:getContentSize()
    
    self.scrollView = cc.ScrollView:create()
    self.scrollView:setViewSize(self.viewSize)
    self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.scrollView:setAnchorPoint(ccp(0, 0))
    self.scrollView:setSwallowsTouches(false)
    
    self.ui.m_infoList:addChild(self.scrollView)

    self.lineBatch = cc.Node:create()
    self.lineBatch:setPositionX(self.viewSize.width / 2)
    
    self.scrollView:addChild(self.lineBatch)

    self.mainNode = cc.Node:create()
    self.mainNode:setPositionX(self.viewSize.width / 2)
    
    self.scrollView:addChild(self.mainNode)

    return true
end

local celldw = 80
local celldh = 160

function ScienceTreeView:refreshView()
    self.mainNode:removeAllChildren()
    self.lineBatch:removeAllChildren()

    local function addLine(sp, ep)
        local dv = ccp(ep.x - sp.x, ep.y - sp.y)
        local dx = dv.x * celldw
        local dy = -dv.y * celldh

        local v1 = ccp(dx, dy)
        local len = math.sqrt(math.pow(dx, 2) + math.pow(dy, 2))
        local startP = ccp((sp.x - 4) * celldw, -(sp.y - 1) * celldh)
        local angle = math.atan2(dy, dx) * 180 / math.pi

        local line = CCLoadSprite:call("createSprite", "kji_line.png")
        local lContenSize = line:getContentSize()
        local scaleY = len / lContenSize.height
        line:setAnchorPoint(ccp(0.5, 0))
        line:setPosition(startP)
        line:setRotation(90 - angle)
        line:setScaleY(scaleY)
        self.lineBatch:addChild(line)
    end

    local scienceData = self.ctrl:getSciDataByTab(self.tab)
    dump(scienceData)
    local maxYLineCnt = 0
    for _, sData in ipairs(scienceData) do
        local cell = Drequire("game.worldCraft.science.ScienceTreeCell"):create(sData.id)
        maxYLineCnt = maxYLineCnt > sData.posY and maxYLineCnt or sData.posY

        local posX = (sData.posX - 4) * celldw
        local posY = -(sData.posY - 1) * celldh
        cell:setZOrder(1)
        cell:setPosition(posX, posY)
        self.mainNode:addChild(cell)

        local vec = splitString(sData.relation, "|")
        for _, location in ipairs(vec) do
            local vec1 = splitString(location, ";")
            if #vec1 == 2 then
                local dPosX = atoi(vec1[2])
                local dPosY = atoi(vec1[1])
                addLine(ccp(sData.posX, sData.posY), ccp(dPosX, dPosY))
            end
        end
    end

    local totalH = (maxYLineCnt + 0.3) * celldh
    self.scrollView:setContentSize(cc.size(self.viewSize.width, totalH))
    self.scrollView:setContentOffset(ccp(0, self.viewSize.height - totalH))
    
    local mpy = totalH - celldh * 0.65
    self.mainNode:setPositionY(mpy)
    self.lineBatch:setPositionY(mpy)
end

function ScienceTreeView:onEnter()
    UIComponent:call("showPopupView", 0)
    self:refreshView()
end

function ScienceTreeView:onExit()

end

return ScienceTreeView