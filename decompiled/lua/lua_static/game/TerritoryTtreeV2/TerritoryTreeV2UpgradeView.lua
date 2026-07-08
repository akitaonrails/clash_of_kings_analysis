 --联盟树种植升级UI 


local Utils = Drequire('game.formationTrain.utils.Utils')
local treeCtr = require("game.TerritoryTtreeV2.TerritoryTreeV2Ctl").getInstance()

local TerritoryTreeV2UpgradeView = class("TerritoryTreeV2UpgradeView", function( )
   return PopupBaseView:create()
end)


local  TreeBuffCell  = class("TreeBuffCell",cc.Layer) 
local  TreeResCell  = class("TreeResCell",cc.Layer) 

local function adaptLabel(label1, label2)
    local px, py = label1:getPosition()
    local lblSize = label1:getContentSize()
    label2:setPosition(cc.p(px+lblSize.width, py))
end

function TerritoryTreeV2UpgradeView:create(params)
	--Common/alliance_tree_v2_face.plist|shengmingzhhishu_di02.png
	CCLoadSprite:doResourceByCommonIndex(504,true)
	CCLoadSprite:call("loadDynamicResourceByName", "alliance_tree_v2_face")

	local view = TerritoryTreeV2UpgradeView.new()
	Drequire("game.TerritoryTtreeV2.TerritoryTreeV2UpgradeView_ui"):create(view)
	if view:initNode(params) then return view end
end

function  TerritoryTreeV2UpgradeView:ctor()

end

function TerritoryTreeV2UpgradeView:setTreeSpine()
	
	self.ui.m_buildNode:removeAllChildren()
     
	local pic = treeCtr:getTreePic(tonumber(self.treeLv+1),tonumber(self.treeSt))
    if pic then 
		pic:setAnchorPoint(ccp(0.5,0.5))
        self.ui.m_buildNode:addChild(pic) 
    end 
    
end 


function TerritoryTreeV2UpgradeView:createAnimation( fileName,jsonName)
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. jsonName
	local atlas = rootPath .. fileName	
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
		if animationObj then			
			return animationObj
		end
	end
	return nil
end

function TerritoryTreeV2UpgradeView:initNode(params) 
	
	self.uiType = (params.doType == "create") and 0 or 1 

    self.params = params
	self.ui.m_title:setString(self.uiType == 0 and getLang("52660604") or getLang("52660605"))
   
	self.maxTreeLevel =  treeCtr:getCreatBuildConfig().maxLevel
	self.treeLv = 0
    self.treeSt = 1

	local hasTree = AllianceManager:call("getInstance"):call("getHaveAllianceTree")

    if hasTree then 
		self.treeLv =  AllianceManager:call("getInstance"):call("getAllianceTreeLevel")
		self.treeSt =  AllianceManager:call("getInstance"):call("getAllianceTreeState")
    end 
    
	self.ui.m_desNextState:setString(treeCtr:getTreeName(tostring(self.treeLv + 1)))
	self.ui.m_buffText:setString(getLang("52660606"))
	
    self.isDemandOk = false 
	self.isResOk = false 
	
	self.ui.m_pLabelTTF3:setString( (self.uiType == 0) and getLang("10200271") or getLang("101274"))
	self:registerTouch()
	self:setTreeSpine()
	
	self:updateBuffList()
	self:updateResList()
	self:updateDemand()
	
    self:updateBtnEnable()
	return true
	
end

function TerritoryTreeV2UpgradeView:updateBtnEnable() --点击按钮
	self.ui.m_btnB:setEnabled(self.isDemandOk and self.isResOk)
end 

function TerritoryTreeV2UpgradeView:updateDemand() --点击按钮
   
-- 624000={0}/{1}
	self.ui.m_pLabelTTF5:setString(getLang("102130")) --要求


	self.ui.m_pLabelPText:setString(getLang("623999")) --623999=联盟人数
	self.ui.m_pLabelFText:setString(getLang("623997")) --623997=联盟战力：
    
	self.ui.m_pLabelPNum:setPositionX(self.ui.m_pLabelPText:getPositionX()+ self.ui.m_pLabelPText:getContentSize().width)
	self.ui.m_pLabelFNum:setPositionX(self.ui.m_pLabelFText:getPositionX()+ self.ui.m_pLabelFText:getContentSize().width)
    
	if self.uiType == 0 then 

		local pMaxNum =  treeCtr:getCreatBuildConfig().tPNum or -1
		local maxForce = treeCtr:getCreatBuildConfig().tFNum or  -1
		
        pMaxNum = tonumber((pMaxNum == "" and -1 or pMaxNum))
		maxForce = tonumber((maxForce == "" and -1  or  maxForce ))
	
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	    local allianceInfo = playerInfo:getProperty("allianceInfo")
        
		local cNum = allianceInfo:getProperty("currentNum")
		local totalForce = allianceInfo:getProperty("totalForce")


         if  pMaxNum  <0 and  maxForce < 0 then 
			self.ui.m_pNode9:setVisible(false)
			self.ui.m_pNode14:setPositionY(self.ui.m_pNode9:getPositionY() + 40)
			self.ui.m_viewBg:setContentSize(cc.size(584,850))
			self.isDemandOk = true 
			return 
		 end 
        
		 if  pMaxNum  < 0 or   maxForce < 0 then 
			
			self.ui.m_pScale9Sprite10:setContentSize(cc.size(562,80))
			self.ui.m_pNode14:setPositionY(-210)
			self.isDemandOk = true 

			self.ui.m_pLabelFText:setVisible(false)
			self.ui.m_pLabelFNum:setVisible(false)

			if   pMaxNum > 0 then 

				self.ui.m_pLabelPText:setString(getLang("623999")) --623999=联盟人数
				self.ui.m_pLabelPNum:setString(getLang("624000",cNum,pMaxNum))
                
				local pColor  = (not (tonumber(cNum) >=  tonumber(pMaxNum))) and ccc3(255,0,0) or ccc3(255,255,255)
				self.ui.m_pLabelPNum:setColor(pColor)
                 
				self.isDemandOk = tonumber(cNum) >=  tonumber(pMaxNum)

			elseif maxForce > 0 then 

                self.ui.m_pLabelPText:setString(getLang("623997")) --623999=联盟战力
				self.ui.m_pLabelPNum:setString(getLang("624000",totalForce,maxForce))
                local fColor  = (not (tonumber(cNum) >=  tonumber(pMaxNum))) and ccc3(255,0,0) or ccc3(255,255,255)
				self.ui.m_pLabelPNum:setColor(fColor)
                self.isDemandOk = tonumber(totalForce) >= tonumber(maxForce)
			end 
			adaptLabel(self.ui.m_pLabelPText,self.ui.m_pLabelPNum)
			return 
		 end 

		self.ui.m_pLabelFText:setVisible(true)
		self.ui.m_pLabelFNum:setVisible(true)

		self.ui.m_pLabelPNum:setString(getLang("624000",cNum,pMaxNum))
		self.ui.m_pLabelFNum:setString(getLang("624000",totalForce,maxForce))
         
		local pColor  = (not (tonumber(cNum) >=  tonumber(pMaxNum))) and ccc3(255,0,0) or ccc3(255,255,255)
		self.ui.m_pLabelPNum:setColor(pColor)

		local fColor  = (not (tonumber(totalForce) >=  tonumber(maxForce))) and ccc3(255,0,0) or ccc3(255,255,255)
		self.ui.m_pLabelFNum:setColor(pColor)
		self.isDemandOk = tonumber(cNum) >=  tonumber(pMaxNum) and  tonumber(totalForce) >= tonumber(maxForce) 
		
		adaptLabel(self.ui.m_pLabelPText,self.ui.m_pLabelPNum)
		adaptLabel(self.ui.m_pLabelFText,self.ui.m_pLabelFNum)
	else 
        
		self.ui.m_pScale9Sprite10:setContentSize(cc.size(562,80))
			self.ui.m_pNode14:setPositionY(-210)

		self.ui.m_pLabelPText:setString(getLang("52660607")..":") --623999=联盟人数
		self.ui.m_pLabelFText:setVisible(false)
		self.ui.m_pLabelFNum:setVisible(false)
        
		local stats =   treeCtr:getTreeStats(self.treeSt)
		local stats1 =  treeCtr:getTreeStats(treeCtr.TREE_STATE_TYPE.TREE_HEALTH)
		self.ui.m_pLabelPNum:setString(stats1)
        
		adaptLabel(self.ui.m_pLabelPText,self.ui.m_pLabelPNum)
		 -- 5 健康 6.凋零 8.枯萎   --1,6,8
		if self.treeSt  == 1 then 
			self.isDemandOk = true 
		else 
			self.ui.m_pLabelPNum:setColor(cc.c3b(255,0,0))
		end 
		
	end 

end 
function TerritoryTreeV2UpgradeView:updateResList() --点击按钮、
       
	if self.uiType == 0 then 
		local res  = treeCtr:getCreatBuildConfig().res
		 
		self.resList ,self.isResOk =  treeCtr:getBaseMaterialList(res)
	else
		self.resList ,self.isResOk =  treeCtr:getMaterialList(tostring(treeCtr.treeTableId + self.treeLv))
	end 
	
	self:initResTableVeiw()
end 

function TerritoryTreeV2UpgradeView:updateBuffList() --点击按钮

	local nextLevel   = self.treeLv
	nextLevel =  (self.uiType ==  0)  and 0 or nextLevel
	if  nextLevel <= self.maxTreeLevel then 
		local buffConfig =  treeCtr:getBuffConfig()
        if buffConfig[tostring(nextLevel)] then 
		    
			self.treeStateConfig = buffConfig[tostring(nextLevel)]
			self.buffList = self.treeStateConfig.buffList
			self:initBuffTableVeiw()
		end 	
	end 

end 	
function TerritoryTreeV2UpgradeView:onClickUpgrade() --点击按钮
	
	if self.uiType == 0 then 
		self:onCreate()
	else 
		self:onUpgrade()
	end 
end 

function TerritoryTreeV2UpgradeView:onCreate() --点击按钮

        WorldController:call("getInstance"):setProperty("buildAllianceTerritory",1)
        WorldController:call("getInstance"):setProperty("allianceTerritoryIndex",tonumber(self.params.targetIndex))
        WorldController:call("getInstance"):setProperty("openTargetIndex", tonumber(self.params.targetIndex))
        WorldController:call("getInstance"):setProperty("allianceTerritoryType", WorldCityType.TERRITORY_TREE_V2)
        WorldController:call("getInstance"):setProperty("allianceTerritoryId", 0)
       
		local point = WorldController:call("getPointByIndex", tonumber(self.params.targetIndex))
		if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
			WorldMapView:call("instance"):call("gotoTilePoint", point)
		else
			SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, tonumber(self.params.targetIndex))
		end
		PopupViewController:call("forceClearAll", true)
end 

function TerritoryTreeV2UpgradeView:onUpgrade() --点击按钮
	local index =  AllianceManager:call("getInstance"):call("getAllianceTreePoint")
	treeCtr:reqTerritoryTreeLevelUp(index)
end 

function TerritoryTreeV2UpgradeView:registerTouch(  )
 local function touchHandle(eventType, x, y)
	 if eventType == "began" then
	   return self:onTouchBegan(x, y)
	   
	 elseif eventType == "moved" then
	 else
		self:onTouchEnded(x, y)
	  end
	
  end
  self.ui.m_pLayerTouch:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
  self.ui.m_pLayerTouch:registerScriptTouchHandler(touchHandle)
  self.ui.m_pLayerTouch:setTouchEnabled(true)
  self.ui.m_pLayerTouch:setSwallowsTouches(true)
end


function TerritoryTreeV2UpgradeView:onTouchBegan( x,y )

	if  not  isTouchInside(self.ui.m_viewBg,x,y) then 

		return true
	end 

	return true 
end

function TerritoryTreeV2UpgradeView:onTouchEnded( x,y )

	if  not  isTouchInside(self.ui.m_viewBg,x,y) then 
		PopupViewController:call("removePopupView", self)
		--local dic1 = CCDictionary:create()
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("175777"))
      --  CCSafeNotificationCenter:postNotification("al.territory.upgrade.databack", dic1)
	end 
end

function TerritoryTreeV2UpgradeView:updateMaterial()

end
function TerritoryTreeV2UpgradeView:requestTreeData()
	PopupViewController:call("removePopupView", self)
end
function TerritoryTreeV2UpgradeView:onEnter( )
	gNotifierCenter:listen("level_tree_sucss", self.requestTreeData, self)

	
end


function TerritoryTreeV2UpgradeView:onExit( )
	gNotifierCenter:ignore("level_tree_sucss", self.requestTreeData, self)
end

function TerritoryTreeV2UpgradeView:onCleanup()

 
end


function TerritoryTreeV2UpgradeView:initBuffTableVeiw(tbl)

    if not self.m_bufftableView then 
        self.m_bufftableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_bufftableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_bufftableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_bufftableView:setDelegate()
        self.m_bufftableView:registerScriptHandler(function(tab, idx) return self:buff_cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_bufftableView:registerScriptHandler(function(tab, idx) return self:buff_tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_bufftableView:registerScriptHandler(function(tab) return self:buff_numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        -- self.m_tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
        self.ui.m_pNodeList:addChild(self.m_bufftableView)
    end 
	self.m_bufftableView:reloadData()
end 

function TerritoryTreeV2UpgradeView:buff_tableCellAtIndex(tabView, idx)
	if (idx >= #self.buffList) then return end
    
    local luaIndex  = idx +1 
	local buffInfo  =  self.buffList[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = TreeBuffCell:create() --默认为0
	end
	cell:updateView(buffInfo)
	return cell
end

function TerritoryTreeV2UpgradeView:buff_numberOfCellsInTableView(tabView)
	return #self.buffList
end

function TerritoryTreeV2UpgradeView:buff_cellSizeForTable(tabView, idx)
	return 330, 36
end


function TerritoryTreeV2UpgradeView:initResTableVeiw(tbl)
     
	local  list_node = self.ui.m_funList2
    if not self.m_restableView then 
        self.m_restableView = cc.TableView:create(list_node:getContentSize())
        self.m_restableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_restableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_restableView:setDelegate()
        self.m_restableView:registerScriptHandler(function(tab, idx) return self:res_cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_restableView:registerScriptHandler(function(tab, idx) return self:res_tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_restableView:registerScriptHandler(function(tab) return self:res_numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        list_node:addChild(self.m_restableView)
    end 
	self.m_restableView:reloadData()
end 

function TerritoryTreeV2UpgradeView:res_tableCellAtIndex(tabView, idx)
	if (idx >= #self.resList) then return end
    
    local luaIndex  = idx +1 
	local resInfo  =  self.resList[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = TreeResCell:create() --默认为0
	end
	cell:updateView(resInfo)
	return cell
end

function TerritoryTreeV2UpgradeView:res_numberOfCellsInTableView(tabView)
	return #self.resList
end

function TerritoryTreeV2UpgradeView:res_cellSizeForTable(tabView, idx)
	return 620,70
end

-------------------------------TreeBuffCell-----------------------------------------------
function TreeBuffCell:create()
	local view = TreeBuffCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"TreeBuffCell.ccbi",0,nil,true,nil)
	if view:initNode() then return view end
end

function  TreeBuffCell:ctor()

end

function TreeBuffCell:initNode()

	return true 
end 

function TreeBuffCell:updateView(buffInfo)
     
	self.ui.m_index:setString(getLang(buffInfo.name)..":")
	self.ui.m_value:setString(buffInfo.value)
	
	self.ui.m_pLabelTTF3:setString(getLang(buffInfo.name))
	local size = self.ui.m_pLabelTTF3:getContentSize()

	if size.width > 150 then
		self.ui.m_value:setPositionX(160)
	else 
		self.ui.m_value:setPositionX(size.width + 10)
	end 
	
	Dprint("buffInfo",buffInfo)
end 
-------------------------------TreeResCell-----------------------------------------------

function TreeResCell:create()
	local view = TreeResCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"TreeResCell.ccbi",0,nil,true,nil)
	if view:initNode() then return view end
end

function  TreeResCell:ctor()

end

function TreeResCell:initNode()
	return true
end 

function TreeResCell:updateView(resInfo)
     
	local resIcon = CCCommonUtilsForLua:call("getResourceIconByType", tonumber(resInfo.type))
	local sp = CCLoadSprite:createSprite(resIcon,CCLoadSpriteType)
	CCCommonUtilsForLua:call("setSpriteMaxSize", sp, 56, true)

	self.ui.m_iconNode:removeAllChildren()
	self.ui.m_iconNode:addChild(sp)

	self.ui.m_okS:setVisible(resInfo.enought)
	self.ui.m_noS:setVisible(not resInfo.enought)

	self.ui.m_neednum:setString("/"..CC_ITOA_K(tonumber(resInfo.limit)))
	self.ui.m_numshow:setString(CC_ITOA_K(resInfo.currency))

	if resInfo.enought then 
		self.ui.m_numshow:setColor(ccc3(184, 172, 132))
		self.ui.m_neednum:setColor(ccc3(184, 172, 132))
	else 
		self.ui.m_numshow:setColor(ccc3(147, 147, 147))
		self.ui.m_neednum:setColor(ccc3(147, 147, 147))
	end 

	adaptLabel(self.ui.m_numshow,self.ui.m_neednum)

end 

return TerritoryTreeV2UpgradeView
