 --主题导航 敦煌


local Utils = Drequire('game.formationTrain.utils.Utils')
local treeCtr = require("game.TerritoryTtreeV2.TerritoryTreeV2Ctl").getInstance()

local  TreeDonateCell  = class("TreeDonateCell",cc.Layer) 

local TerritoryTreeV2DonateView = class("TerritoryTreeV2DonateView", function( )
   return PopupBaseView:create()
end)

function TerritoryTreeV2DonateView:create(pramas)
	loadCommonResource(504, true) 
	loadCommonResource(666, true) 
	local view = TerritoryTreeV2DonateView.new()
	Drequire("game.TerritoryTtreeV2.TerritoryTreeV2DonateView_ui"):create(view, 0)
--	utils.getExtendClass( "Template_ui" ):create(view,"TerritoryTreeV2DonateView.ccbi",0,nil,true,nil)
	if view:initNode(pramas) then return view end
end

function  TerritoryTreeV2DonateView:ctor()

end

function TerritoryTreeV2DonateView:getSpine(spineName)

	local atlas = "sk_"..spineName..".atlas"
	local josn = spineName..".json"
   --'animation' 
  return   self:createAnimation(atlas,josn)
end 

function TerritoryTreeV2DonateView:createAnimation( fileName,jsonName)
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

function TerritoryTreeV2DonateView:initNode(pramas) 
	
    self.ui.m_title:setString(getLang("52660615"))

	self.ui.m_pLabelTTF8:setString(getLang("115866"))
	self.ui.m_pLabelTTF9:setString(getLang("52660627"))
	--self.ui.m_pLabelLevel
	--s
	self.config = pramas
	self.ui.m_pLabelTTF3:setString(getLang("105260"))
	self.ui.m_desNextState:setString(getLang("52660612",self.config.vatality))
	self.totalArr = {}
	self.total = 0
    self:registerTouch()

	self:updateTreeView()
	return true
	
end

function TerritoryTreeV2DonateView:registerTouch(  )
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
   
   
function TerritoryTreeV2DonateView:onTouchBegan( x,y )
   
	   if  not  isTouchInside(self.ui.m_viewBg,x,y) then 
   
		   return true
	   end 
   
	   return true 
end

function TerritoryTreeV2DonateView:updateNumText(type,curValue,curNum)
     
	


	 if  not self.totalArr[type] then 
		self.totalArr[type] = {} 
	 end
	 
	

	 if curNum > 0 then 
		self.totalArr[type].value =  curValue
		self.totalArr[type].curNum =  curNum
	 else 
		self.totalArr[type] = nil 
	 end 

      
	 
	 self.total  = 0 
	 for _, v in pairs(self.totalArr) do 
		self.total = self.total  + v.value
	 end
	
	 self.ui.m_buffText:setString( getLang("52660616")..self.total)
end

function TerritoryTreeV2DonateView:onTouchEnded( x,y )
   
	   if  not  isTouchInside(self.ui.m_viewBg,x,y) then 
		   PopupViewController:call("removePopupView", self)
	   end 
end


-- <Group id="alliance_tree_v2_health_val_donate">
-- <ItemSpec id="54105201" resource_type="21" cos="1" health_val="1"/>
-- <ItemSpec id="54105202" resource_type="22" cos="1" health_val="1"/>
-- <ItemSpec id="54105203" resource_type="23" cos="1" health_val="1"/>
-- <ItemSpec id="54105204" resource_type="24" cos="1" health_val="1"/>

function TerritoryTreeV2DonateView:updateTreeView()
    
	local _donateConfig = treeCtr:getTreeDonateConfig()
     
	self.donateConfig = {} 
	
	for _,_donate in pairs(_donateConfig) do
		local tmp = {}
		tmp.resource_type = _donate.resource_type
		tmp.cos = _donate.cost
		tmp.id = _donate.id
		tmp.health_val = _donate.health_val
		tmp.currency = treeCtr:getResCurrency(tonumber(_donate.resource_type))
		self.donateConfig[#self.donateConfig + 1] = tmp
	end 	
	table.sort(self.donateConfig,function(a,b)
	    return tonumber(a.id) < tonumber(b.id)
	end)
	self:initTableVeiw() 

    self:updateResLimt(self.donateConfig)
end 

function TerritoryTreeV2DonateView:updateResLimt(arr)

     function getInfoNode(info)
		local  node = cc.Node:create()

		local resIcon = CCCommonUtilsForLua:call("getResourceIconByType", tonumber(info.resource_type))
		local sp = CCLoadSprite:createSprite(resIcon,CCLoadSpriteType)
		CCCommonUtilsForLua:call("setSpriteMaxSize", sp, 40, true)
        
		local num  =  CC_ITOA_K(tonumber(info.currency)) 

		local label = CCLabelIF:call("create","")
        label:call("setString",tostring(num))
        label:call("setFontSize",16)
        label:setAnchorPoint(ccp(0,0.5))
        label:setPosition(ccp(20,0))
		
		

		node:addChild(sp)
		node:addChild(label)
		return node
	 end
     
	 for index = 1,#arr do 
		local resNode = getInfoNode(arr[index])
		local x = (index - 1)%4 * 105
		local y =  math.floor((index - 1)/4)  * 56
		resNode:setPosition(ccp(x,y))
		self.ui.m_pNodeIcon:addChild(resNode)
	 end 
	 
end 


function TerritoryTreeV2DonateView:closeTreeView( )
	PopupViewController:call("removePopupView", self)
end 

function TerritoryTreeV2DonateView:onEnter( )
	
	gNotifierCenter:listen("donate_tree_sucss", self.closeTreeView, self)
end


function TerritoryTreeV2DonateView:onExit( )
	gNotifierCenter:ignore("donate_tree_sucss", self.closeTreeView, self)
end

function TerritoryTreeV2DonateView:onClickUpgrade( )

	if next(self.totalArr) ~= nil then 
		treeCtr:reqTerritoryTreeDone(self.totalArr)
	end 
	
end


function TerritoryTreeV2DonateView:initTableVeiw(tbl)

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_funList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        -- self.m_tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
        self.ui.m_funList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function TerritoryTreeV2DonateView:tableCellAtIndex(tabView, idx)
	if (idx >= #self.donateConfig) then return end
    
    local luaIndex  = idx +1 
	local buffInfo  =  self.donateConfig[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = TreeDonateCell:create() --默认为0
		local  func = function(type,value,num)
			self:updateNumText(type,value,num)
		end
		cell:setCallBack(func)
	end
	cell:updateView(buffInfo)
	return cell
end

function TerritoryTreeV2DonateView:numberOfCellsInTableView(tabView)
	return #self.donateConfig
end

function TerritoryTreeV2DonateView:cellSizeForTable(tabView, idx)
	return 600,100
end

function TerritoryTreeV2DonateView:onCleanup()

end

function TerritoryTreeV2DonateView:onButtonExit()

	PopupViewController:call("removePopupView", self)
end

-------------------------------TreeDonateCell-----------------------------------------------
function TreeDonateCell:create()

	CCLoadSprite:doResourceByCommonIndex(504,true)
	CCLoadSprite:doResourceByCommonIndex(3,true)
	CCLoadSprite:call("loadDynamicResourceByName", "alliance_tree_v2_face")

	local view = TreeDonateCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"TreeDonateCell.ccbi",0,nil,true,{"onSubClick","onAddClick"})
	if view:initNode() then return view end
end

function  TreeDonateCell:ctor()

end

function TreeDonateCell:onAddClick()

	local sliderValue = self.m_controlSlider:getValue() + 1
	sliderValue = math.min(self.m_maxNum,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
	--self:changeTitle(self.m_curNum)
end 

function TreeDonateCell:onSubClick()

	local sliderValue = self.m_controlSlider:getValue() - 1
	sliderValue = math.max(0,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
	--self:changeTitle(self.m_curNum)
end 


function TreeDonateCell:initNode()
	return true 
end 

function TreeDonateCell:initEditBox(  )
	--文本框
	self.ui.m_editNode:removeAllChildren()

	local img = CCLoadSprite:call("createScale9Sprite",  "frame_text1.png")  
	--img:setScaleX(0.8)
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(self.ui.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.ui.m_editNode:getContentSize().width / 2,self.ui.m_editNode:getContentSize().height / 2)
	self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBox:setFontSize(22)
	self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) 
	self.m_editBox:setPlaceHolder("0")
	if self.m_maxNum <= 0 then
		self.m_editBox:setPlaceHolder("0")
	end
	self.m_editLastTime = "0"--控制数字输出
	local function editCB (strEventName,pSender)
		if tostring(pSender) == "began" then
		elseif tostring(pSender) == "ended" then
		elseif tostring(pSender) == "return" then
			if self.m_editBox:getText() ~= nil then
				local num = tonumber(self.m_editBox:getText() ) or 0
				num = math.max(math.min(num, self.m_maxNum), 0)
				self.m_curNum = num
				self.m_controlSlider:setValue(self.m_curNum)
				self:changeTitle(self.m_curNum)
			else 
				self.m_curNum = 0
				self.m_controlSlider:setValue(self.m_curNum)
				self:changeTitle(self.m_curNum)
			end
		elseif tostring(pSender) == "changed" then
			if string.len(self.m_editBox:getText()) > 0 and tonumber(self.m_editBox:getText()) == nil then
				self.m_editBox:setText(self.m_editLastTime)
			end
			self.m_editLastTime = self.m_editBox:getText() == "" and "0" or  self.m_editBox:getText()
			if self.m_editLastTime == "0" then 
				self.m_editBox:setText(self.m_editLastTime)
			end 
			if tonumber(self.m_editBox:getText()) ~= nil then
				local num = tonumber(self.m_editBox:getText())
				num = math.max(math.min(num, self.m_maxNum), 0)
				self.m_curNum = num
				self.m_controlSlider:setValue(self.m_curNum)
				self:changeTitle(self.m_curNum)
			end
		end
	end
	self.m_editBox:registerScriptEditBoxHandler(editCB)
	self.ui.m_editNode:addChild(self.m_editBox)
	--滑动条
	local thunmImg = CCLoadSprite:createSprite("ICON_huakuai.png") --滑动条
	local progImg = CCLoadSprite:createSprite( "shengmingzhhishu20.png")
	progImg:setScaleY((self.ui.m_barNode:getContentSize().height - 6) / progImg:getContentSize().height)

	local bgImg =  CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
	--CCLoadSprite:createSprite( "Common666_jingyantili_BG_da2.png") 
	bgImg:setContentSize(self.ui.m_barNode:getContentSize())
	bgImg:setVisible(false)

	self.m_controlSlider = CCSliderBar:call("createSlider",bgImg,progImg,thunmImg)
	-- cc.ControlSlider:create(bgImg,progImg,thunmImg)
    self.m_controlSlider:call("setProgressScaleX", self.ui.m_barNode:getContentSize().width / progImg:getContentSize().width)
	

	self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_controlSlider:setPosition(CCPoint(self.ui.m_barNode:getContentSize().width / 2,self.ui.m_barNode:getContentSize().height / 2))
	self.m_controlSlider:setEnabled( true )
	self.m_controlSlider:setMinimumValue( 0 )
	self.m_controlSlider:setMaximumValue( tonumber(self.m_maxNum) )
	--注册
  	local function valueChanged(pSender)
	    if nil == pSender then
	        return
	    end           
	    local pControl = pSender
	    local changedInt = math.ceil(pControl:getValue())
	    self.m_editBox:setText(tostring(changedInt));
	    self.m_curNum = changedInt
		self:changeTitle(self.m_curNum)
	end
	self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
	self.ui.m_barNode:addChild(self.m_controlSlider)
end

function TreeDonateCell:changeTitle(num)
	self.m_curNum = num
	if self.callBack then 
		local  now_num = self.m_curNum/self.cos * self.health_val
		self.callBack(self.config.resource_type,now_num,self.m_curNum)
	end 
end 

function TreeDonateCell:setCallBack(callBack)
   self.callBack = callBack
end 

function TreeDonateCell:updateView(info)

	
	-- tmp.resource_type = _donate.resource_type
	-- tmp.cos = _donate.cos
	-- tmp.health_val = _donate.health_val
	-- tmp.currency = treeCtr:getResCurrency(_donate)
    self.config = info
	self.cos = tonumber(self.config.cos) 
	self.health_val = tonumber(self.config.health_val) 
	local resIcon = CCCommonUtilsForLua:call("getResourceIconByType", tonumber(info.resource_type))
	local sp = CCLoadSprite:createSprite(resIcon,CCLoadSpriteType)
	CCCommonUtilsForLua:call("setSpriteMaxSize", sp, 56, true)
	self.m_maxNum = tonumber(info.currency) 
	self.m_curNum = 0
     
    self.ui.m_pLabelDes:setString(getLang("52660626",self.cos,self.health_val))
	self.ui.m_pNodeIcon:removeAllChildren()
	self.ui.m_pNodeIcon:addChild(sp)
	--self.ui.m_numMaxText:setString(CC_ITOA_K(self.m_maxNum))
	self.ui.m_numMaxText:setString("/"..self.m_maxNum)
    self:updateProgress()
end 

function TreeDonateCell:updateProgress()
	self:initEditBox()
end 

return TerritoryTreeV2DonateView
