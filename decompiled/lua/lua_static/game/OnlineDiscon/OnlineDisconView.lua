

local  OnlineDisconView = class(" OnlineDisconView", PopupBaseView)

 local  OnlineDisconCtl  = require("game.OnlineDiscon.OnlineDisconCtl").getInstance()
 local ccud = cc.UserDefault:getInstance()


 local  OnlineDisconBarrageCell = class("OnlineDisconBarrageCell", cc.Layer)
 local  OnlineDisconUserCell = class("OnlineDisconUserCell", cc.Layer) --运输线
 
 local mlanguage  =  CCCommonUtilsForLua:call("getLanguage")
 local mDlanguage  = "en"

function OnlineDisconView:create(params)
    local view = OnlineDisconView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "OnlineDiscon_face")
    Drequire("game.OnlineDiscon.OnlineDisconView_ui"):create(view, 2)
    if view:initView(params) then
        return view
    end
end

function OnlineDisconView:initView(params) --
 
    
    self.isTalk = false 
    
    self.ui.m_titleTxt:setString(getLang("52575387"))

    local atlasfile2 = "sk_pub_lighting2.atlas"
    local jsonfile2 = "sk_pub_lighting2.json"
    local pubLight2 = utils.createSpineAnimation(atlasfile2, jsonfile2)
    if pubLight2 then
     
        pubLight2:setAnimation(0, "animation", true)
        self.ui.m_nodeLogo:addChild(pubLight2)

    end 

    
    local atlasfile = "sk_pub_lighting.atlas"
    local jsonfile = "sk_pub_lighting.json"
    local pubLight = utils.createSpineAnimation(atlasfile, jsonfile)
    if pubLight then
     
        pubLight:setAnimation(0, "animation", true)
        self.ui.m_pNodePubLight:addChild(pubLight)

    end 
    

    local atlasfile = "sk_disco_king.atlas"
    local jsonfile = "sk_disco_king.json"
    local jsonfile2 = "sk_disco_king2.json"
    local kingSpine = utils.createSpineAnimation(atlasfile, jsonfile)
    local kingSpine2 = utils.createSpineAnimation(atlasfile, jsonfile2)
    if kingSpine then
     
        kingSpine:setAnimation(0, "animation", true)
        self.ui.m_pNodeKing:addChild(kingSpine)
        self.kingSpine1 = kingSpine
    end 

    if kingSpine2 then
     
        kingSpine2:setAnimation(0, "animation", true)
        self.ui.m_pNodeKing:addChild(kingSpine2)
        kingSpine2:setVisible(false)
        self.kingSpine2 = kingSpine2
    end 

   
    self.musicIndex = 0
    self.userTableArr = {}
    self.userArrMap = {} -- 这里也是的 主角数据单独处理 
    self:setBarrageTextToMap()
    self:initTableVeiw()
    self:updateSound()
    self:initDisconSpine()
    self:initBarrageAear()
    self:updateSoundButton()
    --self:initUserTableVeiw()


    self.userArr  = {} 

    
    self.msgArr = {} 

    self.spineArr  = {} --key uid  node pos  
    
   -- m_pNodeDM
    self.controller_barrage_view = false

    self.ui.m_pNodeDM:setVisible(self.controller_barrage_view)

   
     
    self.userPlayer = nil  --玩家本身单独处理

    self.myUid = utils.getSelfUid()
   -- self:registerTouch()

    self.requesetTime =  -1

    self.barrageIndex = 0
    self.barrageStep = 5

    self.userIndex = 0
    --self:updateTime(dt)

    self.rewardNum = 0
	self.rewardMaxNum  = 0
    return true
end

function OnlineDisconView:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else 
            return self:onTouchEnded(x, y)  
        end
     end
     self.ui.m_pLayerTouch:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self.ui.m_pLayerTouch:registerScriptTouchHandler(touchHandle)
     self.ui.m_pLayerTouch:setTouchEnabled(true)
     self.ui.m_pLayerTouch:setSwallowsTouches(false)
end


function OnlineDisconView:onTouchBegan( x,y )
    --可解锁
    if  isTouchInsideVis(self.ui.m_pLayerDMTouch, x, y) then 
       
        return false    
     end 
      
     if  touchInside(self.ui.m_pLayerTouch, x, y) then 
       
        return true    
     end 
    
     return false 
end

function OnlineDisconView:onTouchMoved(x, y)

end

function  OnlineDisconView:requestReward(uid)

    if  OnlineDisconCtl.rewardMap[uid] then  return end 

    if   self.rewardMaxNum  ~= 0  and  self.rewardNum < self.rewardMaxNum then 

        local isReward = math.random(0,100)

        if isReward % 3 == 0 then 
            OnlineDisconCtl:requestDiscoReward()
            OnlineDisconCtl.rewardMap[uid] = uid
        end 
       
    else 
        
        local isFly , arr = OnlineDisconCtl:isViewPrompt()

        if isFly > 0  then 

            CCCommonUtilsForLua:call("flyHint", "", "", getLang("132291"))

            if isFly == 2 then  --已经跨天，需要重制
                local num =    1
                OnlineDisconCtl:refreshPrompt(os.time(),num)
            end 
            
            if isFly == 1 then  --没跨天，不重制
                local num =    tonumber(arr[2]) +1
                OnlineDisconCtl:refreshPrompt(arr[1],num)
            end  
             
            
        end 
        
    end 
end 
function OnlineDisconView:onTouchEnded(x, y)

    if  isTouchInsideVis(self.ui.m_pLayerDMTouch, x, y) then 
       
        return    
     end 

    self:changeSpineDirection()

    if   self.rewardMaxNum  ~= 0  and  self.rewardNum < self.rewardMaxNum then 
        OnlineDisconCtl:requestDiscoReward()
    else 
        
        local isFly , arr = OnlineDisconCtl:isViewPrompt()

        if isFly > 0  then 

            CCCommonUtilsForLua:call("flyHint", "", "", getLang("132291"))

            if isFly == 2 then  --已经跨天，需要重制
                local num =    1
                OnlineDisconCtl:refreshPrompt(os.time(),num)
            end 
            
            if isFly == 1 then  --没跨天，不重制
                local num =    tonumber(arr[2]) +1
                OnlineDisconCtl:refreshPrompt(arr[1],num)
            end  
             
            
        end 
        
    end 
	
end


function OnlineDisconView:getBarrageNode(userData)
    
    local node = cc.Node:create()
    
    local picName = (userData.gender == "0") and "yunbengdi_gongzhu.png" or "yunbengdi_wangzi.png"

    local headImage = CCLoadSprite:call("createSprite", picName)
    headImage:setScale(0.6)
       
    local text = cc.Label:create()
    text:setSystemFontSize(20)
    

    if userData.uid ==  self.myUid then 
        text:setColor(cc.c3b(255, 215, 0))
    else 
        text:setColor(cc.c3b(255, 255, 255))
        node:setZOrder(1000)
    end 
    text:setAnchorPoint(cc.p(0,0.5))
    local s = self.barrageTextMap[userData.langId][userData.country] or ""

    if s == "" then
        s = self.barrageTextMap[userData.langId][mlanguage] or self.barrageTextMap[userData.langId][mDlanguage] 
    end 
   
    text:setString(s)

    local width =  headImage:getContentSize().width
    local textWidth =  text:getContentSize().width
    node:addChild(headImage)
    node:addChild(text)
    text:setPositionX(width - 30)

    return node ,(textWidth + width)
end 

function OnlineDisconView:updateTime(dt)
   
   
    OnlineDisconCtl:requestDiscoData(0)
end 

function OnlineDisconView:openSchedule()

    if not self.v_scheduleId then
        local  time = tonumber(OnlineDisconCtl.discaonConfig.requestTime) 
     --   self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, time , false)
    end

end 

function OnlineDisconView:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function OnlineDisconView:openUserSchedule()

    if not self.u_scheduleId then

        self.u_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateUserTime(dt) end, 2.5 , false)
        self:updateUserTime(dt)
    end

end 

function OnlineDisconView:closeUserSchedule()
	-- body
	if self.u_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.u_scheduleId)
		self.u_scheduleId = nil
	end
end

function OnlineDisconView:updateUserTime()
     
    self:playJoinRoom()
end 

function OnlineDisconView:openSpineSchedule()

    if not self.s_scheduleId then

        self.s_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateSpine(dt) end, 5 , false)
        self:updateSpine(dt)
    end

end 

function OnlineDisconView:closeSpineSchedule()
	if self.s_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.s_scheduleId)
		self.s_scheduleId = nil
	end
end

function OnlineDisconView:updateSpine()
    local updateStatus = function (spine1, spine2)
        local random = math.random(1,3)
        if random == 1 then
            spine1:setVisible(false)
            spine2:setVisible(true)
            spine2:setAnimation(0, "animation", true)
        elseif random == 2 then
            spine1:setVisible(false)
            spine2:setVisible(true)
            spine2:setAnimation(0, "animation2", true)
        else
            spine1:setVisible(true)
            spine2:setVisible(false)
            spine1:setAnimation(0, "animation", true)
        end
    end
    if self.kingSpine1 and self.kingSpine2 then
        updateStatus(self.kingSpine1, self.kingSpine2)
    end

    for _ ,v in pairs(self.spineArr) do
        local spine1 = v.node:getChildByTag(666)
        local spine2 = v.node:getChildByTag(777)
        if spine1 and spine2 then
            updateStatus(spine1, spine2)
        end
    end 
    
    if   self.userPlayer  then 
        local spine1 =  self.userPlayer.node:getChildByTag(666)
        local spine2 =  self.userPlayer.node:getChildByTag(777)
        if spine1 and spine2 then
            updateStatus(spine1, spine2)
        end
    end 
end 


function OnlineDisconView:openBarrageSchedule()

    if not self.v_scheduleBarrageId then
       
     --   self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
        self.v_scheduleBarrageId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateBarrageTime(dt) end, 0.5 , false)
    end

end 

function OnlineDisconView:closeBarrageSchedule()
	-- body
	if self.v_scheduleBarrageId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleBarrageId)
		self.v_scheduleBarrageId = nil
	end
end


function OnlineDisconView:updateBarrageTime(dt)
    -- self.barrageIndex = 1
    -- self.barrageStep = 5
    if  #self.msgArr  > self.barrageIndex then 
          
        local endIndex =  math.min( #self.msgArr , self.barrageIndex + 5)  
        
        local statIndex =  math.min(#self.msgArr , self.barrageIndex + 1)  
        

            for  index = statIndex ,endIndex do
                self:playBarrage(self.msgArr[index])
            end

         self.barrageIndex = endIndex
    else 

        for index = 1,10 do 

            local rIndex= math.random(1,#self.barrageText)
            local str = self.barrageText[rIndex]
            local userData = {}

            local  sex = math.random(0,100)
            userData.gender = tostring(sex%2) 
            userData.langId = str.id
            userData.country = mlanguage
            self.msgArr[#self.msgArr+1] = userData

        end 
    end 
    
end 
function OnlineDisconView:setBarrageTextToMap()
    local mArr =  OnlineDisconCtl:getBarrageText()
    self.barrageTextMap = {}
    self.barrageText = {}

    for _ ,v in pairs(mArr) do
        self.barrageText[#self.barrageText + 1] = v
        self.barrageTextMap[_] = v
    end
end 

function OnlineDisconView:updateSound()
     
    local   tmpMusic =  OnlineDisconCtl:getMusicConfig()
     
    if #tmpMusic <= 0 then 

        return
    end 
    self.musicIndex = self.musicIndex  + 1
    if self.musicIndex > #tmpMusic then 
        self.musicIndex = 1
    end 
    
    local  musicName = tmpMusic[self.musicIndex].name

    SoundController:call("sharedSound"):call("stopAllMusic")
    SoundController:call("sharedSound"):call("playBGMusic", musicName)

    self:runAction(utils.getDelayAction( tonumber(tmpMusic[self.musicIndex].time) , function (  )
          self:updateSound()
    end))
end 


function OnlineDisconView:updateSoundButton() --
  
   local state = ccud:getBoolForKey("isBGMusicOn",true)
   
    self.ui.m_pMusicOpen:setVisible(state == true)
    self.ui.m_pMusicClose:setVisible(state == false)

    if state then 
        local bgMusicName = SoundController:call("sharedSound"):call("getBG_NAME")
        bgMusicName = tostring(bgMusicName)
        SoundController:call("sharedSound"):call("playBGMusic", bgMusicName)
    
    else 
        SoundController:call("sharedSound"):call("stopAllMusic")
       
    end
end  

function OnlineDisconView:onButtonMusic() --
    local state = ccud:getBoolForKey("isBGMusicOn",true)
    
    if state then 
        ccud:setBoolForKey("isBGMusicOn",false)
        LogController:postEventLog("BI_CLUB_MUSIC_OFF")
    else 
        ccud:setBoolForKey("isBGMusicOn",true)
        LogController:postEventLog("BI_CLUB_MUSIC_ON")
    end 
    ccud:flush()

    self:updateSoundButton()
end 

function OnlineDisconView:initBarrageAear() 
    local posx,posy = self.ui.m_pNodeBAear:getPosition()
    local mBAearSize = self.ui.m_pNodeBAear:getContentSize()
    
    self.mAearHeightMin = 0
    self.mAearHeighMax = mBAearSize.height
    
end
function OnlineDisconView:initDisconSpine(tbl) --蹦迪的人
    local posx,posy = self.ui.m_pNodeAear:getPosition()
    local size  = self.ui.m_pNodeAear:getContentSize()
    

    local realSize =    getWinSize()
    
    self.spinePosArr = {}
    self.stepx, self.stepy = OnlineDisconCtl:getSpineSetp()

    --  self.stepx = 60
    --  self.stepy = 150


    self.ox = posx - size.width/2
    self.oy = posy - size.height/2

    self.row =  math.ceil(size.width / self.stepx) 
    self.rol = math.ceil(size.height / self.stepy) 
    
    
    self.occupySpinePosArr = {}
    self.unOccupySpinePosArr = {}
    for   w = 1,self.row do 
        for r = 1 ,self.rol do  
          local x =   w  * self.stepx - 25
          local y = (r -1) * self.stepy  + (w%2) * 50 
          self.unOccupySpinePosArr[#self.unOccupySpinePosArr+1]  = ccp(x,y)
        end 
    end 

    Dprint("")
end 
function OnlineDisconView:getSpineNode(userData)
   
    local node = cc.Node:create()
    local spineName  =  (userData.gender == "0") and  "sk_disco_princess" or "sk_disco_prince"
    local atlasfile = spineName..".atlas"
    local jsonfile = spineName..".json"

    local mSpine = utils.createSpineAnimation(atlasfile, jsonfile)    
    
    if  mSpine then 
        mSpine:setAnimation(0, "animation", true)
        node:addChild(mSpine)
        mSpine:setTag(666)
        mSpine:setZOrder(100)
    end 

    local spineName2  =  (userData.gender == "0") and  "sk_disco_princess2" or "sk_disco_prince2"
    local jsonfile2 = spineName2..".json"
    local mSpine2 = utils.createSpineAnimation(atlasfile, jsonfile2)  
    if  mSpine2 then 
        mSpine2:setAnimation(0, "animation", true)
        node:addChild(mSpine2)
        mSpine2:setTag(777)
        mSpine2:setZOrder(100)
        mSpine2:setVisible(false)
    end 
    

    local nameNode = cc.Node:create()
    local  server = cc.Label:create()
   
    server:setSystemFontSize(20)
    server:setColor(cc.c3b(230, 205, 124))
    server:setString("("..userData.svrId..")") --‘永久’
    server:setAnchorPoint(cc.p(1,0.5))

    local  name = cc.Label:create()
    name:setSystemFontSize(20)
    name:setColor(cc.c3b(255, 255, 255))
    name:setString(userData.name) --‘永久’\
    name:setAnchorPoint(cc.p(0,0.5))
   

    nameNode:addChild(server)
    nameNode:addChild(name)

    local  serverWidth = server:getContentSize().width
    local  nameWidth = name:getContentSize().width

    local sum = serverWidth + nameWidth
    local sub = sum/2  - serverWidth
    server:setPosition(ccp(-sub,0))
    name:setPosition(ccp(-sub,0))
    

    local colorLayer = cc.LayerColor:create(cc.c4b(255, 255, 255, 255))

        local function touchHandle(eventType, x, y)
            if eventType == "began" then

                if  isTouchInsideVis(self.ui.m_pLayerDMTouch, x, y) then 
       
                    return false    
                 end 

                 return  isTouchInsideVis(colorLayer, x, y)

            elseif eventType == "moved" then  
               -- return self:onTouchMoved(x, y)  
            else 
                if  isTouchInsideVis(self.ui.m_pLayerDMTouch, x, y) then 
       
                    return    
                 end 
                 if mSpine then
                    local sacle = mSpine:getScale()
                    mSpine:setScaleX(sacle * -1)
                    mSpine2:setScaleX(sacle * -1)
                 end
               
                    self:requestReward(userData.uid)
                 
                 
            end
         end
         colorLayer:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
         colorLayer:registerScriptTouchHandler(touchHandle)
         colorLayer:setTouchEnabled(true)
         colorLayer:setSwallowsTouches(false)


    colorLayer:setOpacity(0)
    colorLayer:setContentSize(cc.size(80,160))
    colorLayer:setPositionX(-40)
    node:addChild(colorLayer)
   
   
    return node,nameNode
end

function OnlineDisconView:onButtonTalk()

    self.controller_barrage_view  =  not self.controller_barrage_view

    self.ui.m_pNodeDM:setVisible(self.controller_barrage_view)
end 



function OnlineDisconView:playBarrage(data) 
     
    local node ,len= self:getBarrageNode(data)
    
    local randomY = math.random(self.mAearHeightMin,self.mAearHeighMax)
    
    local offestX =   math.random(-50,50)
    node:setPosition(ccp(700 + offestX,randomY))
    local time = OnlineDisconCtl:getBarrageSpeed()
    -- math.random(200,400)
    -- time = time/100
    --OnlineDisconCtl:getBarrageSpeed()
    local moveAction = cc.MoveTo:create(time,ccp(-len,randomY))
    local callfunc =
        cc.CallFunc:create(
        function()
            node:removeFromParent()
        end
    )
    local sequence = cc.Sequence:create(moveAction, callfunc)
    node:runAction(sequence)

    self.ui.m_pNodeBAear:addChild(node)
end 

function OnlineDisconView:changeSpineDirection() 
      
    for _ ,v in pairs(self.spineArr) do
        local spine = v.node:getChildByTag(666)
        local spine2 = v.node:getChildByTag(777)
        local sacle = spine:getScale()
        spine:setScaleX(sacle * -1)
        spine2:setScaleX(sacle * -1)
    end 
    
    if   self.userPlayer  then 
        local spine =  self.userPlayer.node:getChildByTag(666)
        local spine2 =  self.userPlayer.node:getChildByTag(777)
        local sacle = spine:getScale()
        spine:setScaleX(sacle * -1)
        spine2:setScaleX(sacle * -1)
    end 

end 
function OnlineDisconView:joinPub(userData) --这里要从未占用的坐标拿一个出来
    
    
   if  #self.unOccupySpinePosArr <= 0 then  --还有位置
       
     return 
   end 

    local  index = math.random(1, #self.unOccupySpinePosArr)

    local   pos =  self.unOccupySpinePosArr[index]

    local  offestX = OnlineDisconCtl:getSpineCheapPosX()
    local  offestY =   OnlineDisconCtl:getSpineCheapPosY()
    table.remove(self.unOccupySpinePosArr,index)
    table.insert(self.occupySpinePosArr,pos)
    
    local  spine ,nameNode = self:getSpineNode(userData)

    local data = {} 
    data.node = spine
    data.pos = pos
    data.nameNode = nameNode
    
    local  endPos = ccp(pos.x + offestX,pos.y + offestY)
    if  self.myUid == userData.uid then  --主角不处理
        if  not self.userPlayer  then 
            self.userPlayer  =   data 

            self.ui.m_pNodeAear:addChild(spine)
            self.ui.m_pNodeAear:addChild(nameNode)

            spine:setPosition(endPos)
            nameNode:setPosition(ccp(endPos.x,endPos.y + 180))

            spine:setZOrder(100000-endPos.y)
            nameNode:setZOrder(1000000)
        end 
    else 
        self.spineArr[userData.uid] = data  

        self.ui.m_pNodeAear:addChild(spine)
        self.ui.m_pNodeAear:addChild(nameNode)

        spine:setPosition(endPos)
        nameNode:setPosition(ccp(endPos.x,endPos.y + 180))

        spine:setZOrder(100000-endPos.y)
        nameNode:setZOrder(1000000)
    end 
   
   

    -- 这里需要添随机值
   
    
end 
 

function OnlineDisconView:removeAll(num)
     
    local index = 0
    for  k,v in pairs(self.spineArr) do 

            if   index >=  num then   --这里为了全删除人数会减少
                return
            end 
            self: exitPub({uid = k})
            self.spineArr[k] = nil 
             
            index = index + 1
    end 
    
end 
function OnlineDisconView:exitPub(userData)
    local data =  self.spineArr[userData.uid]   
   
    local update_index = 0
    if data then 
        data.node:removeFromParent()
        data.nameNode:removeFromParent()
        for index = 1, #self.occupySpinePosArr do 
            local pos =  self.occupySpinePosArr[index]
            if pos.x == data.pos.x and pos.y ==data.pos.y then 
                update_index = index
                break 
            end 
        end 

        if update_index > 0 then 
            local pos  = self.occupySpinePosArr[update_index]
            table.remove(self.occupySpinePosArr,update_index)
            table.insert(self.unOccupySpinePosArr,pos)
        end 

    end 


end 

function OnlineDisconView:initTableVeiw(tbl)

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_listDMNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        -- self.m_tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
        self.ui.m_listDMNode:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function OnlineDisconView:tableCellAtIndex(tabView, idx)
	if (idx >= #self.barrageText) then return end
    
    local luaIndex  = idx +1 
	local data =  self.barrageText[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = OnlineDisconBarrageCell:create() --默认为0
	end
	cell:updateCell(data)
	return cell
end

function OnlineDisconView:numberOfCellsInTableView(tabView)

	return #self.barrageText
end

function OnlineDisconView:cellSizeForTable(tabView, idx)
	return 350, 40
end

-- function OnlineDisconView:initUserTableVeiw(tbl)

--     if not self.m_userTableView then 
--         self.m_userTableView = cc.TableView:create(self.ui.m_pNodeUserList:getContentSize())
--         self.m_userTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
--         self.m_userTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
--         self.m_userTableView:setDelegate()
--         self.m_userTableView:registerScriptHandler(function(tab, idx) return self:user_cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
--         self.m_userTableView:registerScriptHandler(function(tab, idx) return self:user_tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
--         self.m_userTableView:registerScriptHandler(function(tab) return self:user_numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
--         -- self.m_tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
--         self.ui.m_pNodeUserList:addChild(self.m_userTableView)
--         self.m_userTableView:setTouchEnabled(false)
--     end 
-- 	self.m_userTableView:reloadData()
-- end 



-- function OnlineDisconView:user_tableCellAtIndex(tabView, idx)
-- 	if (idx >= #self.userTableArr) then return end
    
--     local luaIndex  = idx +1 
-- 	local data =  self.userTableArr[luaIndex]
-- 	local cell = tabView:dequeueCell()
-- 	if not cell then
-- 		cell = OnlineDisconUserCell:create() --默认为0
-- 	end
-- 	cell:updateCell(data)
-- 	return cell
-- end

-- function OnlineDisconView:user_numberOfCellsInTableView(tabView)
    
--      local len = 0
--      if self.userTableArr then 
--         len = #self.userTableArr
--      end 
-- 	return len
-- end

-- function OnlineDisconView:user_cellSizeForTable(tabView, idx)
-- 	return 300, 40
-- end


function OnlineDisconView:discoUpdateView(tbl) --
    
    if  not tbl then return end 

    if not self.isTalk  then 
        if  #tbl.users > 0 then 
            self:removeAll(#tbl.users) --这里排出掉主角
        end 
        local isReload = false 
        for  _ ,v in pairs(tbl.users) do 
            self:joinPub(v)
            if not self.userArrMap[v.uid]  then --没有这个人  可进入房间
                self.userArrMap[v.uid] = v
                self.userTableArr[#self.userTableArr+1] = v.name
            
                isReload = true 
            end 
        end 
    end 
     for  _ ,v in pairs(tbl.msgs) do 
         
        local k = v.uid .. "_"..v.time 
        if not OnlineDisconCtl.msgMapArr[k]  then --没有这个人  可进入房间
            OnlineDisconCtl.msgMapArr[k] = v
            self.msgArr[#self.msgArr + 1] = v
         end 
   end 
    

   self.rewardNum =  tonumber(tbl.rewardNum) 
   self.rewardMaxNum  =  tonumber(tbl.rewardMaxNum) 
   self.isTalk = false 
   
--    if isReload  and  isAction then 
--     self:playJoinRoom()
--    end 
    -- if isReload then 
    --     local curMinOffsetY = self.m_userTableView:minContainerOffset().y
	--     self.m_userTableView:reloadData()

    --     local newMinOffsetY = self.m_userTableView:minContainerOffset().y
    --     self.m_userTableView:setContentOffset(ccp(0, newMinOffsetY - curMinOffsetY))
    --     self.m_userTableView:setContentOffsetInDuration(ccp(0, newMinOffsetY - curMinOffsetY + 200), 0.5)
    -- end 
end  
--self.userIndex 
function OnlineDisconView:playJoinRoom()

    if #self.userTableArr >  self.userIndex  then
        self.userIndex =  self.userIndex + 1
        local tmpUser = self.userTableArr[self.userIndex]
        local lable = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
        lable:setAnchorPoint(0, 0.5)
        lable:setColor(cc.c3b(230,205,124))
        lable:setString(getLang("52575423",tmpUser))  
        
        self.ui.m_pNodeUserList:addChild(lable)
        
         local callBack =  function() 
            lable:removeFromParent()
         end 

         lable:setPosition(cc.p(0, -50))  

        local moveto = cc.MoveTo:create(0.5, cc.p(0, 15))
        local fade_out = cc.FadeOut:create(2)
		local func = cc.CallFunc:create(callBack)
		local sequence = cc.Sequence:create(moveto,fade_out,func)
        lable:runAction(sequence)
    end 
end 


function OnlineDisconView:rewardUpdate(tbl)
    self.rewardNum =  tonumber(tbl.rewardNum) 
    self.rewardMaxNum  =  tonumber(tbl.rewardMaxNum) 
end 

function OnlineDisconView:closeTileView(isSuccse)
      
    self:onButtonTalk()
    
    if isSuccse then 
        self.isTalk  = true 
        OnlineDisconCtl:requestDiscoData(0)
    end 
end 



function OnlineDisconView:onEnter()

     gNotifierCenter:listen("disco_data_update", self.discoUpdateView, self) --只用与打开ui时 刷新
     gNotifierCenter:listen("disco_disco_reward", self.rewardUpdate, self) --只用与打开ui时 刷新
     gNotifierCenter:listen("disco_disco_closeTileView", self.closeTileView, self) --只用与打开ui时 刷新

     OnlineDisconCtl:requestDiscoData(-1)
     self:openSchedule()
     self:openBarrageSchedule()
     self:openUserSchedule()
     self:openSpineSchedule()
end 

function OnlineDisconView:onExit()
     gNotifierCenter:ignore("disco_data_update", self.discoUpdateView, self)
     gNotifierCenter:ignore("disco_disco_reward", self.rewardUpdate, self)
     gNotifierCenter:ignore("disco_disco_closeTileView", self.closeTileView, self)

     if ImperialScene:call("getInstance") ~= nil then
        MyPrint("play ImperialScene music")
        SoundController:call("sharedSound"):call("stopAllMusic")
        SoundController:call("sharedSound"):call("playBGMusic", "m_city_new")
    elseif WorldMapView:call("instance") ~= nil then
        MyPrint("play world music")
        SoundController:call("sharedSound"):call("stopAllMusic")
        SoundController:call("sharedSound"):call("playBGMusic", "m_field_new")
    end
    

    OnlineDisconCtl:requestDiscoExit()
    
    self:closeSchedule()
    self:closeBarrageSchedule()
    self:closeUserSchedule()
    self:closeSpineSchedule()
    self:stopAllActions()
end                                                                                                                                                                                                                                                                                                                                                                                                                                       

function OnlineDisconView:onCloseBtnClick() 
    self:call("closeSelf")
end 







function OnlineDisconBarrageCell:create(params)
    local view = OnlineDisconBarrageCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"OnlineDisconBarrageCell.ccbi",0,nil,true,nil)

    if  view:initView() then  return view end 
end 

function OnlineDisconBarrageCell:initView() 
    self:registerTouch()
    return true
end 



function OnlineDisconBarrageCell:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else 
            return self:onTouchEnded(x, y)  
        end
     end
     self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self:registerScriptTouchHandler(touchHandle)
     self:setTouchEnabled(true)
     self:setSwallowsTouches(false)
end

function OnlineDisconBarrageCell:onTouchBegan( x,y )
    --可解锁
      self.touchPos = ccp(x,y)
      
     if    isTouchInsideVis(self.ui.m_pSpriteBg, x, y) then 

        self.ui.m_pSpriteBg:setScaleX(0.65)
        self.ui.m_pSpriteBg:setScaleY(0.5)
        return true    
     end 
    
     return false 
end

function OnlineDisconBarrageCell:onTouchMoved(x, y)

end
   
function OnlineDisconBarrageCell:onTouchEnded(x, y)
    
    self.ui.m_pSpriteBg:setScaleX(0.7)
    self.ui.m_pSpriteBg:setScaleY(0.6)
    local  dx = math.abs(self.touchPos.x  - x ) 
    local  dy = math.abs(self.touchPos.y  - y ) 

    if dx > 10 or dy > 10 then
    -- body
       return  
    end
    
    
   local nowtime = os.time()
   if  nowtime - self.talkTime > 5 then 
        self.talkTime = nowtime
        OnlineDisconCtl:requestDiscoSendMsg(self.langId,mlanguage)
      --  LuaController:flyHint("", "", getLang("105552"))
        gNotifierCenter:trigger("disco_disco_closeTileView",true)
       -- LuaController:flyHint("", "", getLang("52145764"))
   else 
         LuaController:flyHint("", "", getLang("52145764"))
         gNotifierCenter:trigger("disco_disco_closeTileView",false)
       -- CCCommonUtilsForLua:call("flyText", getLang("52145764"))
   end 
   
end

function OnlineDisconBarrageCell:updateCell(data)
     
   self.langId = data.id  
   local  text = data[mlanguage] or ""

     if text == "" then 
        text =  data[mDlanguage] or ""
     end 
    

    self.ui.m_pLabelLang:setString(text)
    self.talkTime = 0 
   -- mlanguage
end 



-----------------------OnlineDisconUserCell-----------------------

function OnlineDisconUserCell:create(params)
    local view = OnlineDisconUserCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"OnlineDisconUserCell.ccbi",0,nil,true,nil)

    if  view:initView() then  return view end 
end 

function OnlineDisconUserCell:initView() 
 
    return true
end 

function OnlineDisconUserCell:updateCell(data)
     
    self.ui.m_pLabelJoin:setString(getLang("52575423",data))

end 

return  OnlineDisconView