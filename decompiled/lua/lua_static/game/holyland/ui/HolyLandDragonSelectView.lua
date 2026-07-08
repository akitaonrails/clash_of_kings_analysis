

local HolyLandDragonSelectView = class("HolyLandDragonSelectView", PopupBaseView)
local HolyLandDragonSelectCell = class("HolyLandDragonSelectCell",cc.Layer)
local ccud = cc.UserDefault:getInstance()

local DragonState = {
    Dragon_UnActive = 0, -- 未激活
    Dragon_Hatching = 1, -- 孵化中
    Dragon_Hatched  = 2,  -- 孵化完成
    Dragon_Normal   = 3,   -- 正常状态
};

local DragonColor={
    [1]="BG_yingxiongpinzhibeiban_bai.png",
    [2]="BG_yingxiongpinzhibeiban_lv.png",
    [3]="BG_yingxiongpinzhibeiban_lan.png",
    [4]="BG_yingxiongpinzhibeiban_zi.png",
    [5]="BG_yingxiongpinzhibeiban_cheng.png",
    [6]="BG_yingxiongpinzhibeiban_jin.png",
}

function HolyLandDragonSelectView:create(parmas)

	-- CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_map_face")
	-- CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_face")
     

    local view = HolyLandDragonSelectView.new()
    Drequire("game.holyland.ui.HolyLandDragonSelectView_ui"):create(view, 0)
	if view:initView(parmas) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end

function HolyLandDragonSelectView:onCloseBtnClick()
    self:call("closeSelf")
end
function HolyLandDragonSelectView:initTableView()
	-- body

	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end


	local size = self.ui.m_infoList:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_infoList:addChild(self.m_tableView)
    self.m_tableView:reloadData()
   
end

function HolyLandDragonSelectView:numberOfCellsInTableView()
    return math.ceil(#self.dargonList / 3)
end

function HolyLandDragonSelectView:numberOfGridsInCell()
    return 3
end

function HolyLandDragonSelectView:gridSizeForTable()
    return 160, 190
end

function HolyLandDragonSelectView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.dargonList then return end
    
    local cell = tab:dequeueGrid()
    local dragonData = self.dargonList[luaIdx]
    dump(itemData,"itemData")
    if not cell then 
        cell = HolyLandDragonSelectCell:create() 
        local function setSelect(index)
            -- body
            gNotifierCenter:trigger("msg_holyLand_selected_dragon",index)
            self:call("closeSelf")
            
        end
        cell:setSelectFun(setSelect)
    end 

    cell:setData(dragonData,luaIdx,self.selectedDragonId)

	return cell
end

function HolyLandDragonSelectView:ctor()
  
 
end


--miniMap
function HolyLandDragonSelectView:initView(parmas)
    local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end

    self.ui.m_titleLabel:setString(getLang("169040"))
    self:registerScriptHandler(onNodeEvent)
    self.selectedDragonId = parmas.selectedDragonId or ""

    self.dragons = parmas.dragons
    self.dargonList = self:getDargonList()
    self:sortDragonList()
    self:initTableView()

    return true
end


function HolyLandDragonSelectView:getDargonList()
    local dragons = DragonController:call("getDragonVector")
    local indexVec = {}
    local armyInfo = HolyLandController.getInstance():getSelfQueueInfos()
    for index, value in ipairs(dragons) do
        local flag = value:call("getUseFlag")
        local isUse = false --是否被编队
      
        if (not isUse and value:call("getObtain") and value:call("getState") == DragonState.Dragon_Normal  ) then
            table.insert(indexVec, {index=index, dragonId=value:call("getBaseId")})
        end
    end
    
    return indexVec 
end 

--刷新UI的方法
function HolyLandDragonSelectView:onEnter()
end 


function HolyLandDragonSelectView:onClickBtnBack()
  
    PopupViewController:call("removePopupView", self)
end

function HolyLandDragonSelectView:onExit()
end 

function HolyLandDragonSelectView:sortDragonList()

--    table.sort(self.dargonList,function(a,b)
   
--        local v1 = DragonController:call("getInstance"):call("getDragonInfoByIndex",a.index)
--        local v2 =DragonController:call("getInstance"):call("getDragonInfoByIndex",b.index)
        
--        if v1:call("getUseFlag") ~= v2:call("getUseFlag") then 
--         return v1:call("getUseFlag")<v2:call("getUseFlag")
--        elseif v1:call("getGrade") ~= v2:call("getGrade") then 
--         return v1:call("getGrade") > v2:call("getGrade")
--        elseif v1:call("getLevel") ~= v2:call("getLevel") then 
--         return  v1:call("getLevel") > v2:call("getLevel")
--        else 
--         return  v1:call("getIntimacy") > v2:call("getIntimacy")
--        end 

--    end )

end 
--------------------BattleDragonSelectCell-----------------------
function HolyLandDragonSelectCell:create()

    local view = HolyLandDragonSelectCell:new()
    utils.getExtendClass( "Template_ui" ):create(view,"HolyLandDragonSelectCell.ccbi",0,nil,true,nil)
	if view:initView() then
		return  view
	end 
    
   return nil 
end 

function HolyLandDragonSelectCell:setSelectFun(func)
    self.m_selectDelegate = func
end 

function HolyLandDragonSelectCell:setViewSelect(select)
  
end
function HolyLandDragonSelectCell:initView()

    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

    return true
end 


function HolyLandDragonSelectCell:setData(dragonData, index, selectedDragonId)
    self.ui.m_dragonNode:setVisible(true)
    self.m_dragonData = dragonData
    self.ui.m_picNode:removeAllChildren()
    
    local dragonInfo = DragonController:call("getInstance"):call("getDragonInfoByDragonBaseId", self.m_dragonData.dragonId)
    if dragonInfo ~= nil then
        local picName = dragonInfo:call("getHeadPic")
        local pSprite = CCLoadSprite:call("createSprite", picName)

        if pSprite then 
            pSprite:setScale(1.05)
            self.ui.m_picNode:addChild(pSprite)
        end 
       
        local  level  = dragonInfo:call("getLevel")
        self.ui.m_LvLabel:setString("Lv."..level)

        if  dragonInfo:call("getUseFlag") == 1 then 
            self.ui.m_nameLabel:setString(getLang("169143"))
        else 
            self.ui.m_nameLabel:setString(getLang(dragonInfo:call("getName")))
        end 
         
        if self:isCanMarchbyLevel(tonumber(level)) then 
            CCCommonUtilsForLua:setSpriteGray(pSprite, true)
        elseif  dragonInfo:call("getIntimacy") <= 0 then 
            CCCommonUtilsForLua:setSpriteGray(pSprite, true)
        else 
            CCCommonUtilsForLua:setSpriteGray(pSprite, false)
        end 
      
        self.ui.m_heart:setVisible(false)
        self.ui.m_heartNode:setVisible(true)
        self.ui.m_heartProcess:removeAllChildren()
        local isUse = false
        local armyInfo = HolyLandController.getInstance():getSelfQueueInfos()
        for key, v in pairs(armyInfo) do
            local dragonId = v.dragon and v.dragon.dragonId
            if dragonId == dragonData.dragonId  then
                isUse = true
                break
            end
        end
        
        self.ui.m_yesSpr:setVisible(dragonData.dragonId == selectedDragonId or isUse)
         
        local width = 150
        local height = 150 
        local clipNode = CCClipNode:call("create", width, height)

        local intimacyTotal = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new",dragonInfo:call("getItemId"),"friendship")) or 0
        local  per = 0 

        if  intimacyTotal > 0 then 
            per = tonumber(dragonInfo:call("getIntimacy"))/intimacyTotal
        end 
        clipNode:setAnchorPoint(ccp(0.5,0))
        clipNode:setContentSize(cc.size(width, height * per))
        self.ui.m_heartProcess:addChild(clipNode)

        local  fullSpirte = CCLoadSprite:createSprite("dragonHeartFull.png")
         if fullSpirte then 
            fullSpirte:setAnchorPoint(ccp(0.5,0))
            fullSpirte:setPosition(ccp(width/2,0))
            clipNode:addChild(fullSpirte)
         end 


        local type = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", dragonInfo:call("getBaseId"), "color") or 0) 
        if type > 0 then 
            local sfName = "newHero2_head_bg_"..type..".png"
              local nameBGSpf = CCLoadSprite:call("getSF", sfName)
              if nameBGSpf then 
               self.ui.m_bg:setSpriteFrame(nameBGSpf)
              end 
        end 
        local color = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", dragonInfo:call("getBaseId"), "color") or 0)
        local sprBG = DragonColor[color+1]
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprBG)
        if sf then
            self.ui.m_bg:setSpriteFrame(sf)
        end
    end

end 


function HolyLandDragonSelectCell:checkPlayerDragonLevel()
    local ret = false
    local dragons = DragonController:call("getDragonVector")

    if (#dragons == 0) then
        return false
    end

    local dragonConfig = DragonController:call("getInstance"):call("getDragonDataConfig")
    if #dragonConfig <= 5 then
        return false
    end

    if (dragons[1]:call("getLevel") < tonumber(dragonConfig[6])) then
        return false
    end

    return true
end
function HolyLandDragonSelectCell:isCanMarchbyLevel(level)
    local dragonConfig = DragonController:call("getInstance"):call("getDragonDataConfig")
     
    if #dragonConfig > 5 and level < tonumber(dragonConfig[6]) then 
        return true 
    end 

   return false
end 
function HolyLandDragonSelectCell:onTouchBegan(x, y) 
    
    if (isTouchInside(self.ui.m_bg, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end

    return false
end 


function HolyLandDragonSelectCell:onTouchEnded(x, y)  
    
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
    if self.m_selectDelegate then
        -- body
        if self.ui.m_yesSpr:isVisible() then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang("9200258"))
          
            return
        end
    
        self.m_selectDelegate(self.m_dragonData.dragonId)
    end
  --  self:setViewSelect(true)
end

return HolyLandDragonSelectView