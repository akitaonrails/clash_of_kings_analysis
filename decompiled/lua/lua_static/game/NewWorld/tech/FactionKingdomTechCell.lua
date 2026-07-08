--纷争科技 cell

local FactionKingdomTechCell = class("FactionKingdomTechCell", function()
    return cc.Layer:create()
end)

function FactionKingdomTechCell:create()
	local view = FactionKingdomTechCell.new()
	Drequire("game.NewWorld.tech.FactionKingdomTechCell_ui"):create(view, 0)
    view:initView()
	return view
end

function FactionKingdomTechCell:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.ctl = require("game.NewWorld.tech.FactionKingdomTechController").getInstance()
    
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchlayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchlayer:setTouchEnabled(true)
    self.ui.m_touchlayer:setSwallowsTouches(false)
    self:createScroll()
end

function FactionKingdomTechCell:refreshCell(info, idx)
    self.data = info
    -- dump(info)
    -- dump(self.ctl:getMaxLevelById(info.scienceId))
    self.ui.m_icon:setSpriteFrame(CCLoadSprite:call("loadResource", info.icon..".png"))
    self.ui.m_lv:setString( info.scienceLv .."/".. self.ctl:getMaxLevelById(info.scienceId) )
    
    --52248214=第{0}轮开启
    local height = 20
    local missStr = ""
    if self.ctl.turn < self.data.turn then 
        missStr = "   <s 16><c ff0000ff>" .. getLang("52248214", info.turn)
    end
    local titleStr = "<s 16><c a7a7a7ff>"..getLang( info.name) .. " <s 18><c F5C874ff>LV." ..info.scienceLv .. missStr
    self.m_title = IFHyperlinkText:call("create", titleStr, cc.size(400,0), false, false)
    self.m_title:setAnchorPoint(0,1)
    self.m_title:setPositionY(self.m_title:getPositionY() + height)
    self.ui.m_titleNode:removeAllChildren()
    self.ui.m_titleNode:addChild(self.m_title)

    local offset = 0
    local fontSize = self.m_title:getContentSize()
    if info.effectIds == nil or info.effectValues == nil then 
        self.ui.m_desNode:removeAllChildren()
        self.m_scrollView:getContainer():removeAllChildren()
    else
        local effectIds = string.split(info.effectIds, ";")
        local effectValues = string.split(info.effectValues, ";")
        local subStr = tonumber(effectValues[1])
        local strFormat = subStr == math.floor(subStr) and '%0d' or nil
        local desStr = "<s 16><c a7a7a7ff>"..getLang(info.description) .. "<s 18><c F5C874ff>" ..DataController.LuaEffectController:getEffectFormatStr(effectIds[1], effectValues[1], strFormat)
        self.m_des = IFHyperlinkText:call("create", desStr, cc.size(400,0), false, false)
        self.ui.m_desNode:removeAllChildren()
        self.m_scrollView:getContainer():removeAllChildren()
        local size = self.m_des:getContentSize()
        if self.m_des:getContentSize().height > self.ui.m_scrollParent:getContentSize().height then
            size = self.ui.m_scrollParent:getContentSize()
            self.m_scrollView:addChild(self.m_des)
            self.m_scrollView:setContentSize(CCSize(self.ui.m_scrollParent:getContentSize().width, self.m_des:getContentSize().height))
            self.m_scrollView:setContentOffset(CCPoint(0,  self.ui.m_scrollParent:getContentSize().height - self.m_des:getContentSize().height))
        else
            self.m_des:setAnchorPoint(0,1)
            self.m_des:setPositionY(self.m_des:getPositionY() + height)
            self.ui.m_desNode:addChild(self.m_des)
        end
        if size.height > fontSize.height then
            offset = size.height - fontSize.height
        end
    end

    local scoreStr = "<s 16><c a7a7a7ff>"..getLang("52248160") .. "<s 18><c F5C874ff>" .. info.kingdomScore
    self.m_score = IFHyperlinkText:call("create", scoreStr, cc.size(400,0), false, false)
    self.m_score:setAnchorPoint(0,1)
    self.m_score:setPositionY(self.m_score:getPositionY() + height - offset)
    self.ui.m_scoreNode:removeAllChildren()
    self.ui.m_scoreNode:addChild(self.m_score)

    self.ui.m_rec:setString( getLang("52248156") )
    self.ui.m_rec:setVisible( info.isRecommend == 1 )
end

function FactionKingdomTechCell:createScroll()
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_scrollParent:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,1))
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_scrollParent:addChild(scrollView)
    self.m_scrollView = scrollView;  
    self.m_scrollView:setSwallowsTouches(true)    
end


function FactionKingdomTechCell:onTouchBegan(x, y)
	self.onTouch = nil
    if isTouchInside(self.ui.m_touchlayer,x,y) then
        self.onTouch = ccp(x,y)
        return true
    end
    return false
end

function FactionKingdomTechCell:onTouchEnded(x, y)
    if self.onTouch and ccpDistance(self.onTouch,ccp(x,y)) < 20 then
        self:onOpenDonateView()
    end
end

function FactionKingdomTechCell:onOpenDonateView()
    local curFactionState = self.m_ctrl:getFactionState()
    if curFactionState == FACTION_STATE.FIGHTING_STATE or
    curFactionState == FACTION_STATE.AWARD_STATE or
    curFactionState == FACTION_STATE.FINAL_AWARD_STATE then --纷争阶段无法研究王国纷争科技
        LuaController:flyHint("", "", getLang("52248161"))
        return 
    end
    if self.data.isMaxLv then 
        LuaController:flyHint("", "", getLang("52248163"))
        return 
    end

    if self.ctl.turn < self.data.turn then 
        LuaController:flyHint("", "", getLang("52248213", self.data.turn))
        return
    end
    self.ctl:OpenDonateView(self.data)
end

return FactionKingdomTechCell