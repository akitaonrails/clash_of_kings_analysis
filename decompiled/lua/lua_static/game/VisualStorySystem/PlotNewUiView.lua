--主题导航 列王之旅剧情

local PlotNewUiView = class("PlotNewUiView", cc.Layer)
local MaxSelectNum = 3
local SelectNodeY = 434

--- plot.offsetscale：英文分号分隔 x;y;scale（scale 为相对资源原始尺寸的缩放，不叠乘各类型默认 scale）
--- 静态图默认 scale=0.6，Spine 默认=1，领主半身像默认=0.7。
--- 表无该字段 / 读不到 / 空串 / 非可解析文本 → 完全走旧逻辑（只 setScale(default)，不 setPosition）。
--- 单段 "0" 仍视为不配偏移缩放（与历史表常见写法一致）。
local DefaultPlotImageScale = 0.6
local DefaultPlotSpineScale = 1.0
local PlotSpineAnimName = "animation"

--- 无字段或无效内容时返回 nil，调用方勿应用 offsetscale
local function getPlotOffsetScaleRaw(plotId)
    local raw = CCCommonUtilsForLua:call("getPropByIdGroup", "plot", plotId, "offsetscale")
    if raw == nil or raw == false then
        return nil
    end
    if type(raw) ~= "string" then
        if type(raw) == "number" then
            raw = tostring(raw)
        else
            return nil
        end
    end
    raw = string.gsub(raw, "^%s*(.-)%s*$", "%1")
    if raw == "" then
        return nil
    end
    return raw
end

local function parsePlotOffsetScale(raw, defaultWhenIncomplete)
    defaultWhenIncomplete = defaultWhenIncomplete or DefaultPlotImageScale
    if type(raw) ~= "string" or raw == "" then
        return nil
    end
    raw = string.gsub(raw, "^%s*(.-)%s*$", "%1")
    local t = {}
    for part in string.gmatch(raw, "([^;]+)") do
        t[#t + 1] = tonumber(part)
    end
    if #t == 0 then
        return nil
    end
    if #t == 1 then
        if t[1] == nil or t[1] == 0 then
            return nil
        end
        return 0, 0, t[1]
    end
    local ox = t[1] or 0
    local oy = t[2] or 0
    local sc = t[3]
    if sc == nil or sc <= 0 then
        sc = defaultWhenIncomplete
    end
    return ox, oy, sc
end

local function applyPlotOffsetScale(node, plotId, defaultScale)
    local raw = getPlotOffsetScaleRaw(plotId)
    if not raw then
        node:setScale(defaultScale)
        return
    end
    local ox, oy, sc = parsePlotOffsetScale(raw, defaultScale)
    if ox == nil then
        node:setScale(defaultScale)
        return
    end
    node:setScale(sc)
    node:setPosition(cc.p(ox, oy))
end

--- 与 NewPlotView 一致：figure~="1" 且 spine=on 时走 utils.createSpine（热更目录 skinparticle）；失败则回退 PNG
local function buildPlotFigureNode(plotId)
    local figure = CCCommonUtilsForLua:call("getPropByIdGroup", "plot", plotId, "figure")
    local spineOn = CCCommonUtilsForLua:call("getPropByIdGroup", "plot", plotId, "spine") == "on"

    if figure == "1" then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local pic = playerInfo:getProperty("pic")
        local node = CCCommonUtilsForLua:makeRolePortrait(pic)
        applyPlotOffsetScale(node, plotId, 0.7)
        return node
    end

    if spineOn then
        local sk = utils.createSpine(figure, PlotSpineAnimName)
        if sk then
            sk:setAnchorPoint(cc.p(0.5, 0.5))
            applyPlotOffsetScale(sk, plotId, DefaultPlotSpineScale)
            return sk
        end
    end

    local spr = CCLoadSprite:createSprite(figure..".png")
    spr:setAnchorPoint(cc.p(0.5, 0.5))
    applyPlotOffsetScale(spr, plotId, DefaultPlotImageScale)
    return spr
end
function  PlotNewUiView:ctor()
  
end

--spineGuideID 播放单个spine
--startGuideID 剧情的开始ID
--lastCallBack播放到最后剧情一步回调
--endCallBack播放到结束（next是空)回调
function PlotNewUiView:create(plotId)
    CCLoadSprite:call("doResourceByCommonIndex", 888, true)
    CCLoadSprite:call("doResourceByCommonIndex", 999, true)
	local view = PlotNewUiView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"PlotNewUiView.ccbi",0,nil,false,{
    })
   
   if view:initNode(plotId) then return view end
end
function PlotNewUiView:initNode( plotId) 
   
     self:registerTouch()
     -- "1" 对话 2 警报
    self.viewType =   CCCommonUtilsForLua:call("getPropByIdGroup",  "plot", plotId, "showType")
    self.ui.m_nodePlot:setVisible(false)
     self.ui.m_nodeWarning:setVisible(false)
    if self.viewType == "1" then
        self:setPlot(plotId)
        self.ui.m_nodePlot:setVisible(true)
    elseif  self.viewType == "2" then
        self:setWarning(plotId)
         self.ui.m_nodeWarning:setVisible(true)
    end 
  
    return true
end


function PlotNewUiView:setWarning(plotId)

      local spNode =   self.ui.m_nodeFigure2
    --self:setPlotPos(plotId)
    spNode:removeAllChildren()
    local node = buildPlotFigureNode(plotId)
    --这里目前先这样写 后期看是否需要修改表
    --   node:setFlipX(not isFlipX)

    spNode:addChild(node)
    -- local name =  CCCommonUtilsForLua:call("getPropByIdGroup",  "plot", plotId, "name")
    -- self.ui.m_lbName:setString(getLang(name))
    local content =  CCCommonUtilsForLua:call("getPropByIdGroup",  "plot", plotId, "content")
    self.ui.m_lbContent1:setString(getLang(content))
   -- local blur =  CCCommonUtilsForLua:call("getPropByIdGroup",  "plot", plotId, "blur")

end 

function PlotNewUiView:registerTouch(  )
    local function touchHandle(eventType, x, y)
       if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    self.ui.m_layerGuide:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self.ui.m_layerGuide:registerScriptTouchHandler(touchHandle)
    self.ui.m_layerGuide:setTouchEnabled(true)
    self.ui.m_layerGuide:setSwallowsTouches(true)
end
--catch touch
function PlotNewUiView:onTouchBegan( x,y ) 
  return true
end

function PlotNewUiView:onTouchEnded( x,y )
      CCSafeNotificationCenter:postNotification("plot_play_over_script")
end
function PlotNewUiView:setGuideEnd(isGuideFinish)
  
end



function PlotNewUiView:setPlot(plotId)
    local spNode =   self.ui.m_nodeFigure1
    --self:setPlotPos(plotId)
    spNode:removeAllChildren()
    local node = buildPlotFigureNode(plotId)
    --这里目前先这样写 后期看是否需要修改表
    --   node:setFlipX(not isFlipX)

    spNode:addChild(node)
    local name =  CCCommonUtilsForLua:call("getPropByIdGroup",  "plot", plotId, "name")
    self.ui.m_lbName:setString(getLang(name))
    local content =  CCCommonUtilsForLua:call("getPropByIdGroup",  "plot", plotId, "content")
    self.ui.m_lbContent:setString(getLang(content))
    local blur =  CCCommonUtilsForLua:call("getPropByIdGroup",  "plot", plotId, "blur")

end
function PlotNewUiView:setPlotPos(plotId)
    local seat =  CCCommonUtilsForLua:call("getPropByIdGroup",  "plot", plotId, "seat")--垂直方向，1:靠上 2:中间 3:靠下
    local at =  CCCommonUtilsForLua:call("getPropByIdGroup",  "plot", plotId, "at")--位置，1:靠左 2:靠右
    
    local plusMinus = at == "1" and -1 or 1
    local isFlipX = at == "2"
    
    self.ui.m_nodePlot:setVisible(true)

    local posx = isFlipX and self.ui.m_pNodeName2:getPositionX() or self.ui.m_pNodeName1:getPositionX()
    local posy = isFlipX and self.ui.m_pNodeName2:getPositionY() or self.ui.m_pNodeName1:getPositionY()
    self.ui.m_pNodeName:setPosition(ccp(posx,posy))
    self.ui.m_nodeFigure2:setVisible(isFlipX)
    self.ui.m_nodeFigure1:setVisible(not isFlipX)
    
    
    return  isFlipX and self.ui.m_nodeFigure2 or  self.ui.m_nodeFigure1,isFlipX
end


function PlotNewUiView:onEnter( )

end
function PlotNewUiView:onExit( )
   
end
return PlotNewUiView
