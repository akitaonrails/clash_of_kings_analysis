


local BattleBottomAttackPanel = class("BattleBottomAttackPanel")
local ATKHeadNode = class("ATKHeadNode", function()
    return cc.Layer:create()
end)
local BattleAttackHead = class("BattleAttackHead")
local R = tostring
function BattleBottomAttackPanel:ctor(ui,map)
    self.ui = ui
    self.tileMap = map
    self.attackHeadArray ={}
    self.tmpHeadMap = {}
    self.control = DungeonController:getInstance()
    self.configModel = self.control:getConfigModel()

    self.selectIndex = 0
    self.selectId = 1
    -- if  index  ==  1 then 
    --     data.x = "7"
    --     data.y = "5"
    --  elseif index  ==  2 then 
    --     data.x = "7"
    --     data.y = "10"
    --  elseif index  ==  3 then 
    --     data.x = "12"
    --     data.y = "5"
    --  end 
    
    self.m_regularHeadArr = {  -- boss及分身 头像
        {
            x = "7",
            y = "5",
        },
        {
            x = "7",
            y = "10",
        },
        {
            x = "12",
            y = "5",
        },
    }
    self.updateTime = 0
end



function BattleBottomAttackPanel:setCDEndTimeCallback(callback)
    self.cdEndTimeCallback = callback
end

function BattleBottomAttackPanel:initUI(userHp)
    if self.noSafeHp then return end
   -- self.ui.m_uhpTxt:setString(getLang("52585063")) 
	self.noSafeHp = Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidProgressPanle"):create(userHp)
	self.ui.m_noSafePNode:addChild(self.noSafeHp)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_leaveBtn, getLang("52585062")) --52585062 =退出战斗
	--迁城技能图标
	self.moveCityIcon = cc.ProgressTimer:create(CCLoadSprite:createSprite("icon_yidong.png"))
	self.moveCityIcon:setType(kCCProgressTimerTypeRadial)
	self.moveCityIcon:setPercentage(100)
	self.ui.m_moveSkillNode:addChild(self.moveCityIcon)
	--攻击技能图标
	self.attackIcon = cc.ProgressTimer:create(CCLoadSprite:createSprite("icon_gongji.png"))
	self.attackIcon:setType(kCCProgressTimerTypeRadial)
	self.attackIcon:setPercentage(100)
	self.ui.m_attackSkillNode:addChild(self.attackIcon)

    --根据是否可攻击boss，设置不同的按钮文本
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_searchBossBtn, getLang("52585152")) --52585061 =索敌



    local size = 84
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic = playerInfo:getProperty("pic")
    local name  = playerInfo:getProperty("name")
    self.ui.m_uhpTxt:setString(name) 
    local picName = info_pic .. ".png"
	local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
	CCCommonUtilsForLua:setSpriteMaxSize(pic, size, false)
    self.ui.m_pNodeHead:addChild(pic)

    self:updateHelpTable()
end

--头像框类
function BattleBottomAttackPanel:updateHelpTable()
	-- body
    self.m_tableView = cc.TableView:create(self.ui.m_pNodeEnemyList:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
   -- self.m_tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
	self.ui.m_pNodeEnemyList:addChild(self.m_tableView)
	self.m_tableView:reloadData()


end

function BattleBottomAttackPanel:tableCellAtIndex(tabView, idx)
	if (idx >= #self.attackHeadArray) then return end
    
    local luaIndex  = idx +1 
	local master =  self.attackHeadArray[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
        local function setSelect(index)
            -- body
            if (index) == self.selectId then
                -- body
                return 
            end
            local cell =  self.m_tableView:cellAtIndex(self.selectId - 1)
            if cell then
                -- body
                cell:updateSelect(false) 
            end
            self.selectId = index
          
        end
		cell = ATKHeadNode:create(self,setSelect) --默认为0
	end
	cell:updateView(master,luaIndex,luaIndex == self.selectId )
	return cell
end

function BattleBottomAttackPanel:numberOfCellsInTableView(tabView)
	return #self.attackHeadArray
end
function BattleBottomAttackPanel:getTempHeadArr()
    local d = {}
    for  index = 1,#self.m_regularHeadArr do 
         
        local v = self.m_regularHeadArr[index]
        local key =  self.tileMap:conversionKey(v.x, v.y) 
        local obj =  self.tileMap.mapData[key]
        if obj then
            table.insert(d,v)
        end 
    end 

    return d
end 

function BattleBottomAttackPanel:findTagers(data,index)
    
    
    if data.type ==  R(RaidMapTileType.MONSTER_BIG)  then 

        return data
    elseif data.type ==  R(RaidMapTileType.MONSTER) then 
        local tagters = self.tmpHeadMap[ R(RaidMapTileType.MONSTER)]
         
         
        if not tagters then
            return  
        end 
        if #tagters == 1 then
            return tagters[1]
        elseif #tagters > 1 then
           return tagters[math.random(1,#tagters)]
        else 
            return nil 
        end 
    elseif data.type ==  R(RaidMapTileType.BOSS_SEPARATION) or data.type ==  R(RaidMapTileType.BOSS) then 

        local tagters  = self:getTempHeadArr()
        
        if index <=  #tagters  then 
            return tagters[index]
        end 
       
       return data
    end 

    return nil    
end 

function BattleBottomAttackPanel:cellSizeForTable(tabView, idx)
	return 84, 84
end

function BattleBottomAttackPanel:onlyBossToBtnStatus()
 --   self:showAttackEffect()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_searchBossBtn, getLang("52585153")) --52585061 =索敌
end

function BattleBottomAttackPanel:addMonsterToBtnStatus()
   -- self:hideAttackEffect()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_searchBossBtn, getLang("52585152")) --52585061 =索敌
end

function BattleBottomAttackPanel:setActive(active)
    self.active = action
    self.ui.m_bottomAttack:setVisible(active)
end

function BattleBottomAttackPanel:setInfo(userHp, restoreHpNum, totalNum)
    -- if not active then return end
    self.noSafeHp:setHp(userHp)
	-- self.ui.m_aliveNum:setString( (tonumber(totalNum) - tonumber(restoreHpNum)).."/"..totalNum )
	-- self.ui.m_deathNum:setString( restoreHpNum)
end

function BattleBottomAttackPanel:setHp(hp)
    self.noSafeHp:setHp(hp)
end

function BattleBottomAttackPanel:setAttackCDTime(attackCdEndTime)
    if self.attackCdEndTime~=nil and self.attackCdEndTime > 0 then return end
    self.attackCdEndTime = tonumber(attackCdEndTime)
    if self.attackIcon == nil then return end
    if self.attackCdEndTime== nil or self.attackCdEndTime <= 0 then 
        self.attackIcon:setPercentage(100)
        return
    end
    self.attackIcon:setPercentage(0)
    local action = cc.ActionFloat:create(self.attackCdEndTime,0, 100,function ( pro )
		self.attackIcon:setPercentage(pro)
	end)
	self.attackIcon:stopAllActions()
	self.attackIcon:runAction(action)
    self:startUpdate()
end

function BattleBottomAttackPanel:setMoveCDTime(moveCdEndTime)
    if self.moveCdEndTime~=nil and self.moveCdEndTime > 0 then return end
    self.moveCdEndTime = tonumber(moveCdEndTime)
    if self.moveCityIcon == nil then return end
    if self.moveCdEndTime == nil or self.moveCdEndTime <= 0 then 
        self.moveCityIcon:setPercentage(100)
        return
    end
    self.moveCityIcon:setPercentage(0)
	local action = cc.ActionFloat:create(self.moveCdEndTime,0, 100,function ( pro )
		self.moveCityIcon:setPercentage(pro)
	end)
	self.moveCityIcon:stopAllActions()
	self.moveCityIcon:runAction(action)
    self:startUpdate()
end

function BattleBottomAttackPanel:startUpdate()
    if self.m_entry then return end
	self.m_entry = scheduleLuaScriptFunc(self, self.update)
end

function BattleBottomAttackPanel:update()
    if self.attackCdEndTime~= nil and self.attackCdEndTime > 0 then 
        self.ui.m_attackSkillLabel:setString(math.floor(self.attackCdEndTime).."s") --CC_SECTOA(self.attackCdEndTime) )
        self.attackCdEndTime = self.attackCdEndTime  - 1
    else
        --倒计时结束，重新请求网络
        if self.cdEndTimeCallback~= nil then 
            self.ui.m_attackSkillLabel:setString("")
            self.cdEndTimeCallback() 
        end
    end
    if self.moveCdEndTime~=nil and self.moveCdEndTime > 0 then 
        self.ui.m_moveSkillLabel:setString(math.floor(self.moveCdEndTime).."s") --CC_SECTOA(self.moveCdEndTime) )
        self.moveCdEndTime = self.moveCdEndTime  - 1
    else
        --倒计时结束，重新请求网络
        if self.cdEndTimeCallback~= nil then 
            self.ui.m_moveSkillLabel:setString("")
            self.cdEndTimeCallback() 
        end
    end
    if self.m_entry and self.attackCdEndTime~= nil and self.attackCdEndTime <= 0 and self.moveCdEndTime~=nil and self.moveCdEndTime <= 0 then 
        unscheduleLuaScriptFunc(self.m_entry)
        self.ui.m_moveSkillLabel:setString("")
        self.ui.m_attackSkillLabel:setString("")
        self.m_entry = nil
    end
end

function BattleBottomAttackPanel:Destroy()
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
    self.cdEndTimeCallback = nil
    -- self.noSafeHp = nil
end

function BattleBottomAttackPanel:showAttackEffect()
    if self.attackEffect ~= nil then return end
    local atlasfile = "sk_btn_effect_face.atlas"
    local jsonfile = "sk_btn_effect_face.json"
    self.attackEffect = utils.createSpineAnimation(atlasfile, jsonfile)
    --dump(_animationObj)
    if self.attackEffect then
        -- local p = self.ui.m_attackBtn:getPosition()
        -- self.attackEffect:setPosition( ccp(100,200))--ccp(self.ui.m_attackBtn:getPositionX(), self.ui.m_attackBtn:getPositionY()) )
        self.ui.m_attEffectNode:addChild(self.attackEffect)
        self.attackEffect:setAnimation(0, "animation", true)
    end
end

function BattleBottomAttackPanel:hideAttackEffect()
    if self.attackEffect then 
        self.attackEffect:removeFromParent()
        self.attackEffect = nil 
    end
end


function BattleBottomAttackPanel:addAtkHead(tbl) 
    
    if not  tbl then return end 
    for  k,v  in pairs(tbl) do 
        table.insert(self.attackHeadArray,v)
    end 
end 


function BattleBottomAttackPanel:updateAtkHead()
   

   self.attackHeadArray = {}
   self.tmpHeadMap = self.tileMap:getMasterHead()

   local bossList = self.tmpHeadMap[R(RaidMapTileType.BOSS)] 
   if bossList then --只有一个boss 
      table.insert(self.attackHeadArray,bossList[1])
   end 
   
   self:addAtkHead(self.tmpHeadMap[R(RaidMapTileType.BOSS_SEPARATION)])
   
   self:addAtkHead(self.tmpHeadMap[R(RaidMapTileType.MONSTER_BIG)])

   local enemyList1 = self.tmpHeadMap[R(RaidMapTileType.MONSTER)] 
   if enemyList1 and #enemyList1>0 then -- 一个小怪叠加 
    table.insert(self.attackHeadArray,enemyList1[1])
   end 
   
   if self.m_tableView then 
    self.selectId = 1
    self.m_tableView:reloadData()
   end 
  
end 
----------------------点击头像cell 未以后扩展添加一个类型 -------------



function ATKHeadNode:ctor()
   
end


function ATKHeadNode:create(battleNode,callBack)
    local view =  ATKHeadNode.new()
    
    if view:initView(battleNode,callBack) then return view  end 
end


function ATKHeadNode:initView(battleNode,callBack)
      
    
        self.node = cc.Node:create()
        self:registerTouch()
        self.battleNode = battleNode
        self.setSelectFun = callBack
       
        return true
end 
function ATKHeadNode:updateView(masterData,luaIndex,defaultView)
    
    self.masterData = masterData
    self.tableViewIndex = luaIndex
    self.node:removeAllChildren()
    self.iconBg = CCLoadSprite:call("createSprite", "icon_bg.png")
    self.iconBg:setScale(0.82)
    
    self.node:addChild(self.iconBg)

    local monsterCfg =  RaidSystem.getInstance().RaidMonsterConfig:getConfigById(self.masterData.monsterId)
    local picName = monsterCfg.icon or "tile_pop_icon9"
    local headImage  =  CCLoadSprite:call("createSprite", picName..".png", CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
     avatar_clip_node = IFRoundSprite:call("createWithSpriteFrame", headImage:getSpriteFrame(), 50*(cc.Director:getInstance():getIFWinSize().width/640.0))
     avatar_clip_node:setScale(0.65)
     self.node:addChild(avatar_clip_node)
     
     self.iconSelect = CCLoadSprite:call("createSprite", "kongluo_head_select.png")
     self.iconSelect:setPositionY(1)
     self.node:addChild(self.iconSelect)
     self.iconSelect:setVisible(defaultView)
     self.node:setPosition(cc.p(42,42))
     self:addChild(self.node)
    -- self.battleNode.tileMap:checkMap()
    return true 
end 

-- function ATKHeadNode:updateChose(data)
   
--     if data.type == R(RaidMapTileType.MONSTER) or  data.type == R(RaidMapTileType.BOSS) then  --小怪和boss的头像只有一个，因此只判断类型
           
--         self.iconSelect:setVisible(data.type == self.masterData.type)
--     else 
--         self.iconSelect:setVisible(data.x == self.masterData.x and data.y == self.masterData.y)
--     end 
    
-- end

-- function ATKHeadNode:onEnter()

--     gNotifierCenter:listen("MSG_ATKHEAD_CHOSE", self.updateChose, self) 
-- end 

-- function ATKHeadNode:onExit()

--     gNotifierCenter:ignore("MSG_ATKHEAD_CHOSE", self.updateChose, self) 
-- end 

function ATKHeadNode:registerTouch(  )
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
--点击之后发送协议
function ATKHeadNode:onTouchBegan( x,y )
    --可解锁
   
    if  self:isVisible(true) and touchInside(self.iconBg, x, y) then
      
        self.touchPos = ccp(x,y)
        return true
    end
  
end 

function ATKHeadNode:onTouchMoved(x, y)

end
   
function ATKHeadNode:onTouchEnded(x, y)
    

    local  dx = math.abs(self.touchPos.x  - x ) 
    local  dy = math.abs(self.touchPos.y  - y ) 

    if dx > 10 or dy > 10 then
    -- body
     return  
    end
    
    
    if  #self.battleNode.attackHeadArray == 0 then return end  
      

    if self.setSelectFun then 
        self.setSelectFun(self.tableViewIndex)
    end 
    self.iconSelect:setVisible(true)
    local data  =  self.battleNode:findTagers(self.masterData,self.tableViewIndex)
    -- 这里findTagers 
    if data ~= nil then
		self.battleNode.tileMap:gotoTileAndShowAtk(data.x, data.y)
	end

end

function ATKHeadNode:updateSelect(isView)
    self.iconSelect:setVisible(isView)
end 
-- local function setSelect(index)
--     -- body
--     if (index) == self.selectId then
--         -- body
--         return 
--     end
--     local cell =  self.m_tableView:getGrideAtIndex(self.selectId - 1)
--     if cell then
--         -- body
--         cell:updateSelect(false) 
--     end
--     self.selectId = index
--     self:updateViewIcon()
-- end
-- cell:setSelectFun(setSelect)
return BattleBottomAttackPanel