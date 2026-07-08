--[[ 
	领主试炼奖励预览界面
	2019.8.27	Awen
 ]]
local BattlePassPreViewNew = class("BattlePassPreViewNew", function() return PopupBaseView:create() end)
local BattlePassController = require("game.activity.battlepass6.BattlePassControllerNew").getInstance()

function BattlePassPreViewNew.create(data)
    local view = BattlePassPreViewNew.new(data)
    Drequire("game.activity.battlepass6.BattlePassPreView_ui"):create(view, 0)
    registerTouchHandler(view)
    view:setTouchEnabled(true)
    if view:initView(data) then return view end
end
 
function BattlePassPreViewNew:initView( data)
    CCLoadSprite:call("doResourceByCommonIndex", 3, true)

    local _temp =  data or {
        {title = "664002", icon = "PlayerInsignia_Gold", rewards = BattlePassController:getRewardsByType(3)},   --664002=黄金令牌
        {title = "664001", icon = "PlayerInsignia_Silver", rewards = BattlePassController:getRewardsByType(2)}, --664001=白银令牌
        {title = "664000", icon = "PlayerInsignia_stone", rewards = BattlePassController:getRewardsByType(1)},  --664000=青铜令牌
    }
    
    self.ui.m_nodeList:removeAllChildren()
    local _scrollView = cc.ScrollView:create()
    local _viewSize = self.ui.m_nodeList:getContentSize()
    _scrollView:setViewSize(_viewSize)
    _scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    _scrollView:ignoreAnchorPointForPosition(true)
    _scrollView:setClippingToBounds(true)
    _scrollView:setBounceable(true)
    self.ui.m_nodeList:addChild(_scrollView) 


    local _height = 0
    local _nodeMain = cc.Node:create()
    local _itemSize = cc.size(70, 70)
    local _space = 15
    local _column = 5
    local _itemOffsetX = (_viewSize.width - _itemSize.width * _column - _space * (_column - 1)) / 2

    for i,v in ipairs(_temp or {}) do
        local _nodeTitle = Drequire("game.activity.battlepass6.BattlePassBoxPreCell"):create()
        _nodeTitle:refreshCell(v, i)
        _nodeMain:addChild(_nodeTitle)
        _height = _height + _nodeTitle:getContentSize().height
        _nodeTitle:setPosition(cc.p(0, -_height))
        if v.rewards then
            for ii,vv in pairs(v.rewards or {}) do
                local node = cc.Node:create()
                node:setContentSize(_itemSize)
            
                local itemNode = cc.Node:create()
                node:addChild(itemNode)  
                itemNode:setPosition(cc.p(_itemSize.width/2,_itemSize.height/2))
                LibaoCommonFunc.createItemInfoShow(vv, itemNode, _itemSize.width, nil, nil, nil, true)
    
                local itemNumBg = CCLoadSprite:call("createSprite", "BG_yingxiongdengji.png")
                node:addChild(itemNumBg)
                itemNumBg:setScaleX(-1)
                itemNumBg:setAnchorPoint(0, 0.5)
                itemNumBg:setPosition(cc.p(_itemSize.width, 10)) 

                local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 17, cc.size(0.0,0))
                node:addChild(itemNumLabel)
                itemNumLabel:setAnchorPoint(1, 0.5)
                itemNumLabel:setPosition(cc.p(_itemSize.width, 10))  
                itemNumLabel:setString("x"..CC_CMDITOA(vv.itemNum)) 

                _nodeMain:addChild(node)
    
                local curColumn = ii % _column 
                if curColumn == 0 then
                    curColumn = _column
                end 
                local curRaw = math.ceil(ii / _column)
                
                local x = _itemSize.width*(curColumn - 1) + _space * (curColumn-1) + _itemOffsetX
                local y = - _height - (_itemSize.height*(curRaw) + _space*(curRaw -1)) - 10
                node:setPosition(x,y)             
            end
            _height = _height + math.ceil((#v.rewards) / _column) * (_itemSize.height + _space)
        end
    end

    _scrollView:addChild(_nodeMain)
    _nodeMain:setPosition(cc.p(0, _height))
    _nodeMain:setAnchorPoint(cc.p(0, 1))
    _scrollView:setContentSize(cc.size(_viewSize.width, _height))
    _scrollView:setContentOffset(cc.p(0, _viewSize.height - _height))

    return true
end


function BattlePassPreViewNew:onClickBtnClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removePopupView", self)
end

function BattlePassPreViewNew:onTouchBegan(x, y)
    if touchInside(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function BattlePassPreViewNew:onTouchMoved(x, y)
end

function BattlePassPreViewNew:onTouchEnded(x, y)
    self:onClickBtnClose()
end

return BattlePassPreViewNew
