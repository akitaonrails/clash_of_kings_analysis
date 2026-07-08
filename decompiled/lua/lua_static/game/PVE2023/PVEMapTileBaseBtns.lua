--pve地图点击建筑的菜单
-- 点击建筑的菜单
local PVEMapTileBaseBtns = class('PVEMapTileBaseBtns', cc.Layer)
local PVEMapBuildBtn = class('PVEMapBuildBtn', cc.Node)
local Position = {
    {cc.p(0, 136)},
    {cc.p(-136, 0), cc.p(136, 0)},
    {cc.p(-136, 0),cc.p(136, 0),cc.p(0, 136)},
    {cc.p(-136, 0),cc.p(-85, 108), cc.p(85, 108), cc.p(136, 0)},
    {cc.p(-116, -60),cc.p(-116, 60), cc.p(116, -60), cc.p(116, 60), cc.p(0, -136)},
}

local ArrowPosition = {
    {cc.p(66, 118)},
    {cc.p(120, 66), cc.p(13, 66)},
    {cc.p(120, 66),cc.p(13, 66),cc.p(66, 118)},
    {cc.p(120, 66),cc.p(105, 30), cc.p(30, 30), cc.p(13, 66)},
    {cc.p(120, 66),cc.p(105, 30), cc.p(13, 66), cc.p(30, 30), cc.p(66, 118)},
}

local ArrowRotation = {
    {-90},
    {0, -180},
    {0,-180,-90},
    {0,45, 135, -180},
    {0,45, -180, 135, -90},
}


function PVEMapTileBaseBtns:ctor(index)
    self.index = index
    self.btns = {}
    CCBLoadFile('PVETileBtns', self)
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self.m_dataList = {}
    self:addFunBtn()
   
end

function PVEMapTileBaseBtns:addBtn(param)
    table.insert(self.m_dataList,param)
end
function PVEMapTileBaseBtns:addFunBtn()
    --子类重写这个函数添加按钮信息

end
--点击收藏按钮
function PVEMapTileBaseBtns:onClickCollect()
    
end
--点击分享按钮
function PVEMapTileBaseBtns:onAddClick()
    
end
function PVEMapTileBaseBtns:initBtns()
    -- 创建按钮列表
    self.m_nodeBtns:removeAllChildren()
    self.btns = {}
    if not self.m_dataList then
        return
    end
    self.accGoldBtn = nil
    self.m_lastTime = 0
    local dataList = self.m_dataList
    local posConfig = Position[#dataList]
    local arrowPosConfig = ArrowPosition[#dataList]
    local arrowRoConfig = ArrowRotation[#dataList]
    for i,v in ipairs(dataList) do
        
        local nodeBtn = PVEMapBuildBtn:create(v)
        self.btns[v.key or tostring(i)]= nodeBtn
        self.m_nodeBtns:addChild(nodeBtn)
        local pos = posConfig[i]
        local a_p = arrowPosConfig[i]
        local a_r = arrowRoConfig[i]
        if pos then
            nodeBtn:setPosition(pos)
        end

        if a_p and a_r then
            nodeBtn:setArrowConfig(a_p, a_r)
        end

    end
end
function PVEMapTileBaseBtns:getBtn(key)
    return  self.btns[key]
end
function PVEMapTileBaseBtns:onShow()
    -- 展示
    local instance =  PVEMapController:call("getInstance")
	local pt = instance:call("getTilePtByIndex",  self.index)
    local ptStr = table.concat({"X:",pt.x,",","Y:",pt.y})
    self.m_tilePoint:setString(ptStr)
    self:initBtns()
    self:setVisible(true)
    self.m_toolNode:setScale(0)
    local scale_to = cc.ScaleTo:create(0.1,1,1)
    self.m_toolNode:runAction(cc.Sequence:create(scale_to))
   
end


function PVEMapTileBaseBtns:onHide()
    -- 隐藏
    local scale_to = cc.ScaleTo:create(0.1,0,0)
    local callFunc =  cc.CallFunc:create(function()
        self:setVisible(false)
    end)
    self.m_toolNode:runAction(cc.Sequence:create(scale_to,callFunc))
    CCSafeNotificationCenter:postNotification("MSG_PVE_TILE_BTNS_HIDE")
end
function PVEMapTileBaseBtns:onTouchBegan(x, y)
    -- body
    if self:isVisible() and isTouchInside(self.m_touchNode, x, y) then
        return true
    end
end

function PVEMapTileBaseBtns:onTouchMoved(x, y)
    -- body
end

function PVEMapTileBaseBtns:onTouchEnded(x, y)
    -- body
end

function PVEMapTileBaseBtns:onEnter()
end

function PVEMapTileBaseBtns:onExit()
   
end

function PVEMapTileBaseBtns:resetPosition(index, data)
    Position[index] = data
end

function PVEMapTileBaseBtns:resetArrowPosition(index, data)
    ArrowPosition[index] = data
end

function PVEMapTileBaseBtns:resetArrowRotation(index, data)
    ArrowRotation[index] = data
end

----------------btn-----------------------
function PVEMapBuildBtn:create(btnConfig)
    local btn = PVEMapBuildBtn.new()
    CCBLoadFile('PVETileBtn', btn)
    btn:initBtn(btnConfig)
    return btn
end

function PVEMapBuildBtn:initBtn(btnConfig)
    self.m_btnConfig = btnConfig
    local icon = btnConfig.icon
    local text = btnConfig.text
    local callback = btnConfig.callback
    local scale = btnConfig.scale
    if icon and text and callback then
        -- 通用
        self.m_icon1Node:removeAllChildren()
        local icon = CCLoadSprite:createSprite(icon)
        icon:setTag(99)
        CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 96, false)
        self.m_icon1Node:addChild(icon)
        self.m_name2:setString(getLang(text))
        if scale then
            self.m_sprArrow:setVisible(true)
            self:setScale(atoi(scale))
        end
    end
end

function PVEMapBuildBtn:setArrowConfig(pos, rota)
    self.m_sprArrow:setPosition(pos)
    self.m_sprArrow:setRotation(rota)
end

function PVEMapBuildBtn:onButtonClick()
    -- 点击按钮
    if  self.m_btnConfig.callback then
        self.m_btnConfig.callback(self.m_btnConfig)
    end
end

return PVEMapTileBaseBtns