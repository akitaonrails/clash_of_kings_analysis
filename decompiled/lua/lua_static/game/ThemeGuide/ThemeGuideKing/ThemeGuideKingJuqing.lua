--主题导航 列王之旅剧情

local ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local ThemeGuideKingJuqing = class("ThemeGuideKingJuqing", cc.Layer)
local MaxSelectNum = 3
local SelectNodeY = 434
function  ThemeGuideKingJuqing:ctor()
  
end

--spineGuideID 播放单个spine
--startGuideID 剧情的开始ID
--lastCallBack播放到最后剧情一步回调
--endCallBack播放到结束（next是空)回调
function ThemeGuideKingJuqing:create(size,param)

    CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuide_ytlds_duihua_face")
	local view = ThemeGuideKingJuqing.new()
	utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideJuqing.ccbi",0,size,false,{
        "onControlButtonFinish",
        "onClickSel1",
        "onClickSel2",
        "onClickSel3"
    })
   
   if view:initNode(size,param) then return view end
end
function ThemeGuideKingJuqing:initNode( size,param) 
    self.anis = {}
    self.plotHeight = size.height

    self.ui.m_nodePlot:setPositionY(self.ui.m_nodePlot:getPositionY()+100)
    self:registerTouch()
    if param then
        self:setPlayAni(param)
    end
    return true
end

function ThemeGuideKingJuqing:setPlayAni(param)
    self.param = param
    self.m_isSelect = false --当前是否是多选一
    self.m_selectIds = {}--有2选1选择的引导
     
    if  param.spineGuideID then
        -- 播放单个spine
        self:setSpine( CCCommonUtilsForLua:call("getPropByIdGroup",  "guide", param.spineGuideID, "para1"))
        return
    end

    if  self.param.buttonName then 
        self.ui.m_pLabelTTFButton:setString(getLang(self.param.buttonName))
    end 
    self.curGuideId = param.startGuideID
    self:startPlayAni()
end


function  ThemeGuideKingJuqing:nextPlayAni(guideId)
    self.m_isSelect = false --当前是否是多选一
    self.m_selectIds = {}--有2选1选择的引导
    self.anis = {}

    self.curGuideId = guideId
    self:startPlayAni()

end
function ThemeGuideKingJuqing:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        end
    end
    self.ui.m_layerGuide:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self.ui.m_layerGuide:registerScriptTouchHandler(touchHandle)
    self.ui.m_layerGuide:setTouchEnabled(false)
    self.ui.m_layerGuide:setSwallowsTouches(true)
end
function ThemeGuideKingJuqing:onTouchBegan( x,y )
    if  self.ui.m_layerGuide:isVisible(true) and touchInside( self.ui.m_layerGuide, x, y) then
        if self.m_isSelect then
            -- 必须点按钮
            return true
        end
        self:touchNext()
        return true
    end
    return false

end
function ThemeGuideKingJuqing:setGuideEnd(isGuideFinish)
    -- self.ui.m_layerGuide:setTouchEnabled(false)
    -- self.ui.m_nodePlot:setVisible(false)
    -- self.ui.m_layerColor:setVisible(false)
    -- if  self.param.endCallBack then
    --     self.param.endCallBack(self.m_selectIds)
    -- end

    -- if self.param.buttonCallBack then 
    --     self.ui.m_pControlButton101:setVisible(true)
    -- end 
end
function ThemeGuideKingJuqing:touchNext(nextGuideId)


    if self.param.buttonCallBack  then
        -- body
        if CCCommonUtilsForLua:call("getPropByIdGroup",  "guide", self.curGuideId, "next") == "" then
             self.ui.m_pControlButton101:setVisible(true)
             return 
        end 
    end
    
    if  self.curGuideId == "" then
        self:setGuideEnd()
        return
    end

  
    self.curGuideId = nextGuideId or CCCommonUtilsForLua:call("getPropByIdGroup",  "guide", self.curGuideId, "next")
    self:startPlayAni()
end
function ThemeGuideKingJuqing:startPlayAni()
    if  self.curGuideId == "" then
       -- self:setGuideEnd()
        return
    end
    --判断是不是剧情的最后一步
    if CCCommonUtilsForLua:call("getPropByIdGroup",  "guide", self.curGuideId, "next") == "" then
        if self.param.lastCallBack then
            self.param.lastCallBack()
        end

        if self.param.buttonCallBack then 
            self.ui.m_pControlButton101:setVisible(true)
            return 
        end 
    end
    --多选一
    self:setSelectNode()
    --guide表
    local plot =  CCCommonUtilsForLua:call("getPropByIdGroup",  "guide", self.curGuideId, "plot")
    self.ui.m_layerGuide:setTouchEnabled(plot ~= "")
    local cartoon = CCCommonUtilsForLua:call("getPropByIdGroup",  "guide", self.curGuideId, "cartoon")
    if plot ~= "" then
        self:setPlot(plot)
    elseif cartoon == "ThemeGuideSpine" then
        local para1 = CCCommonUtilsForLua:call("getPropByIdGroup",  "guide", self.curGuideId, "para1")
        local lag = CCCommonUtilsForLua:call("getPropByIdGroup",  "guide", self.curGuideId, "lag")
        self:setSpine(para1,lag,true)
    end
end

function ThemeGuideKingJuqing:setSelectNode()
    -- 处理多选一的引导
    local area = CCCommonUtilsForLua:call("getPropByIdGroup",  "guide", self.curGuideId, "area")
    self.m_isSelect = area == "plot_continue_switch"
    self.ui.m_nodeSelect:setVisible(self.m_isSelect)
    if not self.m_isSelect then
        return
    end
    self.ui.m_nodeSelect:setPositionY(SelectNodeY)
    local next = CCCommonUtilsForLua:call("getPropByIdGroup",  "guide", self.curGuideId, "next")
    next = string.split(next, '|')
    local dialogs = CCCommonUtilsForLua:call("getPropByIdGroup",  "guide", self.curGuideId, "para1")
    dialogs = string.split(dialogs, '|')
    for i = 1, MaxSelectNum do
        local dialog = dialogs[i]
        self.ui['m_btnSel'..i]:setVisible(dialog ~= nil)
        if dialog then
            self.ui['m_lblNum'..i]:setString(i..'.')
            self.ui['m_lblSel'..i]:setString(getLang(dialog))
            self.ui['m_btnSel'..i].guideId = next[i] --设置按钮的guideId
        end
    end

end

function ThemeGuideKingJuqing:setSpine(para1,lag,isNeedNext)
   -- para1="shangluchuanshuo;loop;-10,0;0"
    local Utils = Drequire('game.formationTrain.utils.Utils')
    local para = string.split(para1,"|")
    for i,v in ipairs(para) do
        --v = "jsonName;aniname;x,y;1"
        v = string.split(v,";")
        local ani
        if self.anis[v[1]] then
            ani = self.anis[v[1]]
        else
            ani = Utils.createSpine( v[1],v[2])
            self.anis[v[1]] = ani
            if ani then
                self.ui.m_nodeScroll:addChild(ani)
            end
        end
        if ani then
            ani:setAnimation(0, v[2], v[4] == "1")
            local pos = string.split(v[3],",")
            ani:setPosition(ccp(tonumber(pos[1]),tonumber(pos[2])))
         -- ani:setPosition(ccp(tonumber(pos[1]),-10))
            --延迟多少秒
            if not isNeedNext then
                return
            end
            local function playEnd()
                self.curGuideId = CCCommonUtilsForLua:call("getPropByIdGroup",  "guide", self.curGuideId, "next")
                self:startPlayAni()
            end
            local delaytime = lag ~= "" and tonumber(lag) or 0
            runTimeDelayFunc(self, playEnd, delaytime)
        end
	end
end
function ThemeGuideKingJuqing:setPlot(plotId)
    local spNode ,isFlipX=   self:setPlotPos(plotId)
    local figure =  CCCommonUtilsForLua:call("getPropByIdGroup",  "plot", plotId, "figure")
    spNode:removeAllChildren()
    local node 
    if figure == "1" then
        --显示领主半身像
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	    local pic = playerInfo:getProperty("pic")
        node = CCCommonUtilsForLua:makeRolePortrait(pic)
        node:setScale(0.7)
    else
        node = CCLoadSprite:createSprite(figure..".png")
        node:setAnchorPoint(cc.p(0.5,0.5))

        if figure == "guide_atlantis_kunbao" then
            -- body
            node:setScale(1.2)
        else 
            node:setScale(0.6)
        end
        --这里目前先这样写 后期看是否需要修改表
        node:setFlipX(not isFlipX) 
    end
    
    spNode:addChild(node)
    local name =  CCCommonUtilsForLua:call("getPropByIdGroup",  "plot", plotId, "name")
    self.ui.m_lbName:setString(getLang(name))
    local content =  CCCommonUtilsForLua:call("getPropByIdGroup",  "plot", plotId, "content")
    self.ui.m_lbContent:setString(getLang(content))
    local blur =  CCCommonUtilsForLua:call("getPropByIdGroup",  "plot", plotId, "blur")
    self.ui.m_layerColor:setVisible(blur == "on")
    --adapt selectNode
    if self.ui.m_nodeSelect:isVisible() then
        self.ui.m_nodeSelect:setPositionY(SelectNodeY-self.ui.m_lbContent:getContentSize().height)
    end
end
function ThemeGuideKingJuqing:setPlotPos(plotId)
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



function ThemeGuideKingJuqing:onControlButtonFinish()
    
    if  self.param.buttonCallBack then 
        self.param.buttonCallBack()
    end 
end 

function ThemeGuideKingJuqing:onClickSel1(pSender)
    local guideId = pSender.guideId
    table.insert(self.m_selectIds, guideId)
    self:touchNext(guideId)
end
function ThemeGuideKingJuqing:onClickSel2(pSender)
    local guideId = pSender.guideId
    table.insert(self.m_selectIds, guideId)
    self:touchNext(guideId)
end
function ThemeGuideKingJuqing:onClickSel3(pSender)
    local guideId = pSender.guideId
    table.insert(self.m_selectIds, guideId)
    self:touchNext(guideId)
end

function ThemeGuideKingJuqing:onEnter( )
	
end
function ThemeGuideKingJuqing:onExit( )
   
end
return ThemeGuideKingJuqing
