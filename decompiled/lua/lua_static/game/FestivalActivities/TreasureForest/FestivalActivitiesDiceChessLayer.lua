---珍宝森林，棋盘界面
local FestivalActivitiesDiceChessLayer =
    class(
    "FestivalActivitiesDiceChessLayer",
    function()
        return cc.Layer:create()
    end
)
--棋子
local FestivalActivitiesDiceChessItem = class("FestivalActivitiesDiceChessItem", function (  )
    return cc.Node:create()
end)


function FestivalActivitiesDiceChessLayer:create(data)
    local view = FestivalActivitiesDiceChessLayer.new(data)
    Drequire("game.FestivalActivities.TreasureForest.FestivalActivitiesDiceChessLayer_ui"):create(view, 0)
    if view:initView(data) then
        return view
    end
end

function FestivalActivitiesDiceChessLayer:initView(data)
    if not data then
        return false
    end
   
    self.actId = data.actId
    
    local posX = -356
    local posY = -90
    local width = 120
    local height = 117
    local column = 5 --固定5 列
  
    local chessData = data.chessData
    
    self.chessNum = #data.chessData
  
    -- 计算layer高度
    local rows = math.ceil((self.chessNum - column*2)/2) + 2
  
    self:setContentSize(self:getContentSize().width, rows * height + 150)
  
    self.ui.m_mainNode:setPositionY(rows * 117 + 150)

      --背景图
        local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
        --pic = "forest_bg.png,prcious_bg.png"
        local  bgPic = string.split(pic,",")
        self.ui.m_nodebg:removeAllChildren()
        local bg = CCLoadSprite:call("createSprite", bgPic[ data.chessType])
        bg:setAnchorPoint(cc.p(0.5,1))
        self.ui.m_nodebg:addChild(bg)

        ---背景spine
        local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
        --para2 = "sk_treasureForest1.atlas;treasureForest1.json;animation;5,0|sk_treasureForest2.atlas;treasureForest2.json;animation;5,-5"
        local aniStr = string.split(para2,"|")
        aniStr = aniStr[data.chessType]
        local animation = string.split(aniStr,";") or {}
       
        self.ui.m_nodeBgAni:removeAllChildren()
        if #animation > 2 then
             local ani = self:createAnimation(animation[1],animation[2],animation[3])
            if ani then
                 self.ui.m_nodeBgAni:addChild(ani)
                 local pos  = string.split(animation[4],",")
                 ani:setPosition(cc.p(pos[1],pos[2]))
            end
        end
       
        --层数背景
        self.ui.m_nodeFloorbg:removeAllChildren()
        local para3 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3")
         --para3 = "title_1.png,title_2.png"
        local  titlebg = string.split(para3,",")
        self.ui.m_nodeFloorbg:addChild(CCLoadSprite:call("createSprite", titlebg[ data.chessType]))

        self.ui.m_lbFloor:setString(getLang("670855",tonumber(data.floor)+1))


   
    -- 绘制棋盘
    for i = 1, #chessData do
        -- 计算位置
        if i <= column then
            posX = posX + width
        elseif i <=  column + rows -1 then
            posY = posY - height
        elseif i <=  column*2 + rows -2 then
            posX = posX - width
        else
            posY = posY + height
        end
        chessData[i].actId =  self.actId
        local itemNode = FestivalActivitiesDiceChessItem:create(chessData[i])
       
        self.ui.m_mainNode:addChild(itemNode)
        itemNode:setPosition(cc.p(posX, posY))
        self["itemNode"..i] = itemNode
    end
    -- 添加棋子
    self.chessPos = 1 + data.chessPos
    self.m_chessObj = self:createAnimation("sk_kingdomWar_chess.atlas","chess.json","dj")
    if  self.m_chessObj  then
        self.ui.m_mainNode:addChild( self.m_chessObj)
        self.m_chessObj:setPosition(cc.p( self["itemNode"..self.chessPos]:getPositionX(), self["itemNode"..self.chessPos]:getPositionY()-10))
    end
    return true
end

function FestivalActivitiesDiceChessLayer:createAnimation( fileName,jsonName,name)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. jsonName
    local atlas = rootPath .. fileName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then
            animationObj:setAnimation(0, name, true)           
            return animationObj
        end
    end
    return nil
end


function FestivalActivitiesDiceChessLayer:refreshUI(data)
   
    for i = 1,  self.chessNum do
        if self["itemNode"..i] and data.chessdata[i] then
            self["itemNode"..i]:refreshState(data.chessdata[i])
        end
    end 
    if self.m_chessObj then
        self.chessPos =   self.chessPos >=  #data.chessdata and 1 or self.chessPos
        self.m_chessObj:setPosition(cc.p( self["itemNode"..self.chessPos]:getPositionX(), self["itemNode"..self.chessPos]:getPositionY()-10)) 
    end

    self.ui.m_lbFloor:setString(getLang("670855",tonumber(data.floor)+1))


end

function FestivalActivitiesDiceChessLayer:jumpAni(jumpNum)
    if self.m_chessObj then
        self.aimChessPos = self.chessPos + jumpNum
        if self.aimChessPos > self.chessNum -1 then
            self.aimChessPos = self.chessNum
        end
        self.m_chessObj:setAnimation(0, "tiao", true)
        local move = cc.MoveTo:create(0.35, cc.p(self["itemNode"..self.chessPos+1]:getPositionX(),self["itemNode"..self.chessPos+1]:getPositionY()-10))
        local function callback()
            self.chessPos = self.chessPos + 1
            if self.aimChessPos > self.chessPos then
                local move = cc.MoveTo:create(0.35, cc.p(self["itemNode"..self.chessPos+1]:getPositionX(),self["itemNode"..self.chessPos+1]:getPositionY()-10))
                self.m_chessObj:runAction(cc.Sequence:create(move, cc.DelayTime:create(0.45),self.m_callFunc))
                self["itemNode"..self.chessPos+1]:runAction(cc.Sequence:create(cc.DelayTime:create(0.4),cc.MoveBy:create(0.1,cc.p(0,-10)),cc.MoveBy:create(0.1,cc.p(0,10))))
            else
                self.m_chessObj:setAnimation(0, "dj", true)
                local dict = CCDictionary:create()
                dict:setObject(CCString:create(self.actId), "activityId")
                CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
                CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
              
             end
        end
        self.m_callFunc = cc.CallFunc:create(callback)
        self.m_chessObj:runAction(cc.Sequence:create(move,cc.DelayTime:create(0.45), self.m_callFunc))
        self["itemNode"..self.chessPos+1]:runAction(cc.Sequence:create(cc.DelayTime:create(0.4),cc.MoveBy:create(0.1,cc.p(0,-10)),cc.MoveBy:create(0.1,cc.p(0,10))))
        
    end
end

function FestivalActivitiesDiceChessLayer:onEnter()
    local function callback(ref)
        local tbl = dictToLuaTable(ref)
        if tbl.jumpNum and tonumber(tbl.jumpNum) > 0 then
            self:jumpAni(tonumber(tbl.jumpNum))
        end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_CHESS_JUMP")
    
end

function FestivalActivitiesDiceChessLayer:onExit()
    unregisterScriptObserver(self, "MSG_CHESS_JUMP")
end


-------棋盘上的奖励-------------


function FestivalActivitiesDiceChessItem:create(data)
    local view = FestivalActivitiesDiceChessItem.new(data)
    CCBLoadFile('FestivalActivitiesDiceChessItem', view)
    if view:initView(data) then
        return view
    end
end
function FestivalActivitiesDiceChessItem:initView(data)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.bgPic = ""
    self.m_sprStart:setVisible(data.rewardId == "0")
    self.m_itemNode:setVisible(data.rewardId ~= "0")
    self.rewardId = data.rewardId
    self.data = data
    self:getRewardBack()
    self:refreshState(data)
    return true
end
function FestivalActivitiesDiceChessItem:getRewardBack( ... )
    -- body
    local rwdData = GlobalData:call("getCachedRewardData",self.rewardId)
    rwdData = arrayToLuaTable(rwdData)   
   if next(rwdData) == nil then
      GlobalData:call("requestRewardData", self.rewardId)
   else
       self.m_nodeItem:removeAllChildren()
        self.m_nodeItemBg:removeAllChildren()
        local item = {itemId = rwdData[1].value.id,num = rwdData[1].value.num,type = 0 }
        local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(item.itemId))
        local color = atoi(tinfo:getProperty("color"))
       
        local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.data.actId, "para1")
        --para1 = "gray.png,green.png,blue.png,purple.png,orange.png,gold.png"
        local itemBg = string.split(para1,",")
        self.m_nodeItemBg:addChild(CCLoadSprite:call("createSprite", itemBg[color+1]))

        LibaoCommonFunc.createItemInfoShow(item, self.m_nodeItem, 75, nil, nil, nil, true) 
      
        self.m_nodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
        self.m_lbItemNum:setString("x"..item.num)
        self.m_lbNum:setString(self.data.index)

   end


end
function FestivalActivitiesDiceChessItem:onEnter( ... )
    -- body
   registerScriptObserver(self,self.getRewardBack,"MSG_GET_REWARD_DETAIL_BACK")  
end
function FestivalActivitiesDiceChessItem:onExit( ... )
    -- body
    unregisterScriptObserver(self,"MSG_GET_REWARD_DETAIL_BACK") 
end

function FestivalActivitiesDiceChessItem :refreshState(data)
    self.m_sprGreen:setVisible(data.status == "1")
    if data.bgpic ~= self.bgPic then
        self.m_nodeBg:removeAllChildren()
        local  bg = CCLoadSprite:call("createSprite", data.bgPic)
        self.m_nodeBg:addChild(bg)
    end
end 

return FestivalActivitiesDiceChessLayer
