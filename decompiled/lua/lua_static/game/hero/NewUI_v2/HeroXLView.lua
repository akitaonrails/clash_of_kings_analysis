-- 【英雄属性：属性洗练和英雄属性】

local HeroXLView = class("HeroXLView", function()
        return PopupBaseView:create()
    end
)
HeroXLView.__index = HeroXLView

local HeroManager = require("game.hero.HeroManager")

local HeroXLView_Cell_Height = 110
local HeroXLView_Cell_Width = 610
local infoListDelta = 1
local HeroEffectSX_Cell_Width = 600
local HeroEffectSX_Cell_Height = 35
local dataList = {}--洗练前台表
local notLockCZNum = 0
local valueMostList = {}
local XLFreePosX = 0
local XLFreePosY = 0
local lastGoldNum = nil
local lastFragmentNum = nil
local dataListActionTable = {}
local jindutiaoSpeed = 1
-- 洗练类型
HeroXLType = 
{
    HeroXLActive = 1, -- 激活
	HeroXLCZ = 2, -- 词条
	HeroXLSX = 3, -- 属性
	HeroXLOther = 4, -- 属性
	HeroXLLock = 5, -- 锁定 
	HeroXLBack = 6 -- 保存、返回
}
local colorBlue = "<c 159ff6ff>"
local colorPurpul = "<c b138f6ff>"
local colorOrange = "<c f5720cff>"
local colorGold = "<c fff600ff>"
------------------------------------------ NewHeroEffectSXCell Start --------------------------------------------
local NewHeroEffectSXCell = class("NewHeroEffectSXCell", function()
    return cc.Node:create()
end)

function NewHeroEffectSXCell:create(title,num,showTopLine)
    local ret = NewHeroEffectSXCell.new()
    if ret:init(title,num,showTopLine) == false then
        return nil
    end
    return ret
end

function NewHeroEffectSXCell:init(title,num,showTopLine)
    --初始化界面
    self.m_title = title
    self.m_num = num

    self:setContentSize(CCSizeMake(HeroEffectSX_Cell_Width, HeroEffectSX_Cell_Height))

    if showTopLine then
        self:addCellLine(HeroEffectSX_Cell_Height-1)
    end
    self:addCellLine(1)

    local point = CCLoadSprite:call("createSprite", "DEC_wenzifuhao.png")
    point:setPosition(cc.p(25, HeroEffectSX_Cell_Height / 2))
    self:addChild(point)
 
    local label1 = cc.Label:createWithSystemFont(title, "Helvetica", 18, cc.size(0.0,0))
    label1:setAnchorPoint(cc.p(0, 0.5))
    label1:setPosition(cc.p(40, HeroEffectSX_Cell_Height / 2))
    self:addChild(label1)
    label1:setColor(cc.c3b(151, 132, 97))

    local label2 = cc.Label:createWithSystemFont(num, "Helvetica", 18, cc.size(0.0,0))
    label2:setAnchorPoint(cc.p(1, 0.5))
    label2:setPosition(cc.p(560, HeroEffectSX_Cell_Height/2))
    self:addChild(label2)
    label2:setColor(cc.c3b(132, 233, 170))
    self.lblValue = label2
    return true
end

function NewHeroEffectSXCell:adjustSOKPro( add )
	-- 调整骑士之剑的属性
	self.lblValue:setPositionX(460)
	if add ~= '' then
		local label2 = cc.Label:createWithSystemFont(add, "Helvetica", 18, cc.size(0.0,0))
	    label2:setAnchorPoint(cc.p(1, 0.5))
	    label2:setPosition(cc.p(560, HeroEffectSX_Cell_Height/2))
	    self:addChild(label2)
	    label2:setColor(cc.c3b(132, 233, 170))
	end
end

function NewHeroEffectSXCell:addCellLine(posY)
    local line = CCLoadSprite:call("createScale9Sprite", "DEC_fengexian02.png")
    line:setContentSize(cc.size(HeroEffectSX_Cell_Width,4)) 
    self:addChild(line)
    line:setOpacity(50)
    line:setAnchorPoint(0.5,0.5)
    local winSize = cc.Director:getInstance():getIFWinSize()
    line:setPosition(winSize.width/2,tonumber(posY))
end
------------------------------------------ NewHeroEffectSXCell End --------------------------------------------

------------------------------------------ HeroXLViewCell Start --------------------------------------------
local HeroXLViewCell = class("HeroXLViewCell", function()
    return cc.Layer:create()
end)

function HeroXLViewCell:create(myIndex,heroInfo,heroId,xlType)
    local ret = HeroXLViewCell.new()
    if ret:init(myIndex,heroInfo,heroId,xlType) == false then
    	return nil
    end
    return ret
end

function HeroXLViewCell:init(myIndex,heroInfo,heroId,xlType)
	--初始化界面
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/HeroPropertyCellForLua_v2.ccbi"

  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("HeroXLViewCell loadccb error")
		return false
	end

	self:setContentSize(nodeccb:getContentSize())
  	self:addChild(nodeccb)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	self.ccbNode = nodeccb
  	self.ccbNode:registerScriptHandler(onNodeEvent)

  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)

    self.xlType = xlType
    self.m_heroId = heroId
    self.m_cellIndex = myIndex
    self.m_heroInfo = heroInfo
    self.m_isLock = true
    self.m_nowScale = 0
    self.m_cellId = ""
    self.m_unlockGoodsId = self.m_heroInfo.goods_id
    self.m_nowUnlockGoodsNum = 0
    self.m_maxUnlockGoodsNum = 0
	self.node_lockCanActive:setVisible(false)
    self.spr_jindutiaoRed:setVisible(false)
    self.spr_jindutiaoGreen:setVisible(false)
    self.spr_jindutiaoGreen:setColor(cc.c4b(23,255,20, 255))
    self.node_lockParticle:setScale(1.4)
	self:refreshCell()

	return true
end

function HeroXLViewCell:onClickBtnUnlock(  )
	self:refineActive()
end

function HeroXLViewCell:refineActive(  )
	HeroManager.heroRefineActive(tonumber(self.m_heroId))
end
function HeroXLViewCell:refineLock( lockTag )
	HeroManager.heroRefineLock(tonumber(self.m_heroId),tonumber(self.m_cellIndex),tonumber(lockTag))
end
function HeroXLViewCell:onTouchBegan(x, y)
	if self.node_lock:isVisible() then
		if self.node_lockCanActive:isVisible() and self.spr_lockYellow:isVisible() and isTouchInside(self.spr_lockYellow,x,y) then
			-- self:refineActive()
			return true
		elseif self.node_lockCanNotActive:isVisible() and self.spr_lockBlack:isVisible() and isTouchInside(self.spr_lockBlack,x,y) and tonumber(self.m_nowUnlockGoodsNum) < tonumber(self.m_maxUnlockGoodsNum) then
            local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
            PopupViewController:addPopupView(ItemGetMethodView:create(tostring(self.m_unlockGoodsId)))
			return true
		elseif self.node_lockCanNotActive:isVisible() == false and isTouchInside(self.m_isLockBgSprite,x,y) and self.m_lockNode:isVisible() then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("102515"))
			return true
		end
	end
	if self.node_unlock:isVisible() then
		if self.spr_touchLock:isVisible() and isTouchInside(self.spr_touchLock,x,y) then
			self:refineLock(0)
			return true
		end
		if self.spr_touchLockOpen:isVisible() and isTouchInside(self.spr_touchLockOpen,x,y) then
			if notLockCZNum > 1 then
				self:refineLock(1)
			elseif notLockCZNum <= 1 then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("169800"))
			end
			return true
		end
	end
	return false
end

function HeroXLViewCell:onTouchMoved(x, y)
end

function HeroXLViewCell:onTouchEnded(x, y)
end

function HeroXLViewCell:xlUpAction(  )
	self.spr_jindutiaoGreen:setVisible(false)
	self.spr_jindutiaoRed:setVisible(false)
end

function HeroXLViewCell:xlDonwAction(  )
	self.spr_jindutiaoRed:setVisible(false)
end

function HeroXLViewCell:refreshCell()
	--dump(self.m_heroInfo,"HeroXLViewCell setData start self.m_heroInfo")
	CCCommonUtilsForLua:setButtonTitle(self.m_btnUnlock, getLang("102113")) 
	local unloclNum = #self.m_heroInfo.propertyList
	self.m_btnUnlock:setVisible(false)
	if self.m_heroInfo.propertyList and self.m_heroInfo.propertyList[self.m_cellIndex] then --解锁
		self.node_lock:setVisible(false)
		self.node_unlock:setVisible(true)
		if self.m_heroInfo.propertyList[self.m_cellIndex].id then
			self.m_cellId = tostring(self.m_heroInfo.propertyList[self.m_cellIndex].id)
			self.m_isLock = self.m_heroInfo.propertyList[self.m_cellIndex].isLock
			local cellTitle = CCCommonUtilsForLua:call("getPropById", tostring(self.m_cellId), "name")
			local hyperText1 = "<c ca965dff>"..getLang(cellTitle)
			if self.m_isLock then
				hyperText1 = "<c cac2b9ff>"..getLang(cellTitle)
			end
			
		        hyperText1 = "<s 18>"..hyperText1
		    local dateLabel1 = IFHyperlinkText:call("create",hyperText1,cc.size(600,0),false,false)
		    dateLabel1:setAnchorPoint(cc.p(0,0.5))
		    self.node_txtContent:addChild(dateLabel1)

			self.node_lockParticle:removeAllChildren()
			if self.m_isLock then
				self.spr_touchLock:setVisible(true)
				self.spr_touchLockOpen:setVisible(false)
			else
		        local particle1 = ParticleController:call("createParticle", "HeroRebuild_"..tostring(0))
		        local particle2 = ParticleController:call("createParticle", "HeroRebuild_"..tostring(1))
		        self.node_lockParticle:addChild(particle1)
		        self.node_lockParticle:addChild(particle2)
				self.spr_touchLock:setVisible(false)
				self.spr_touchLockOpen:setVisible(true)
				if self.xlType == HeroXLType.HeroXLCZ then
	    			local skewto1 = cc.ScaleTo:create(0.1, 1,0)
					local skewto2 = cc.ScaleTo:create(0.3, 1, 1)
					local seq = cc.Sequence:create(skewto1,skewto2)
					self.node_txtContent:stopAllActions()
					self.node_txtContent:runAction(seq)
				end
			end
			if self.m_heroInfo.canbackrefinepropertylist and #self.m_heroInfo.canbackrefinepropertylist > 0 then
				if tonumber(self.m_heroInfo.canbackrefinepropertylist[self.m_cellIndex].maxvalue) == 0 then
					self.m_nowScale = 0
				else
					self.m_nowScale = self.m_heroInfo.canbackrefinepropertylist[self.m_cellIndex].value / self.m_heroInfo.canbackrefinepropertylist[self.m_cellIndex].maxvalue
				end
			else				
				if tonumber(self.m_heroInfo.propertyList[self.m_cellIndex].maxvalue) == 0 then
					self.m_nowScale = 0
				else
					self.m_nowScale = self.m_heroInfo.propertyList[self.m_cellIndex].value / self.m_heroInfo.propertyList[self.m_cellIndex].maxvalue
				end
			end
				
			self.m_nowScale = math.max(0,self.m_nowScale)
			self.m_nowScale = math.min(1,self.m_nowScale)
			local cellTitle = dataList[self.m_cellId].name
			local tmpStr = self.m_heroInfo.propertyList[self.m_cellIndex].value
			tmpStr = string.format("%.2f",tmpStr)
			local buff = dataList[self.m_cellId].buff
			local show = dataList[self.m_cellId].show
			if buff == "1" then
                tmpStr = "-"..tostring(tmpStr)
            elseif buff == "2" then
                tmpStr = "+"..tostring(tmpStr)
            else
                tmpStr = tostring(tmpStr)
            end
            if show == "0" then
                tmpStr = tmpStr.."%"
            end
		    --3个刻度，25%，50%，75%.分别是蓝、紫、橙、金。
		    local scaleColor = colorBlue
		    local tempScale = 0
		    if tonumber(self.m_heroInfo.propertyList[self.m_cellIndex].maxvalue) > 0 then
				tempScale = self.m_heroInfo.propertyList[self.m_cellIndex].value / self.m_heroInfo.propertyList[self.m_cellIndex].maxvalue
			end
			local colorPercent = string.split(HeroManager.generalRefineColorPercent,"|")
			if #colorPercent == 3 then
			    if tempScale <= tonumber(colorPercent[1]) / 100 then
			    	scaleColor = colorBlue
		    	elseif tempScale > tonumber(colorPercent[1]) / 100 and tempScale <= tonumber(colorPercent[2]) / 100 then
			    	scaleColor = colorPurpul
		    	elseif tempScale > tonumber(colorPercent[2]) / 100 and tempScale <= tonumber(colorPercent[3]) / 100 then
			    	scaleColor = colorOrange
		    	elseif tempScale > tonumber(colorPercent[3]) / 100 then
			    	scaleColor = colorGold
		    	end
		    end
			local hyperText = scaleColor..tmpStr
		        hyperText = "<s 18>"..hyperText

		    if HeroXLType.HeroXLSX == self.xlType or HeroXLType.HeroXLOther == self.xlType or HeroXLType.HeroXLCZ == self.xlType or HeroXLType.HeroXLLock == self.xlType then
			    if self.m_heroInfo.canbackrefinepropertylist and self.m_heroInfo.canbackrefinepropertylist[self.m_cellIndex] and self.m_heroInfo.canbackrefinepropertylist[self.m_cellIndex].value then 
			    	if tonumber(self.m_heroInfo.canbackrefinepropertylist[self.m_cellIndex].value) > tonumber(self.m_heroInfo.propertyList[self.m_cellIndex].value) then--升
			    		self.spr_jindutiaoGreen:setVisible(true)
			    		self.spr_jindutiaoRed:setVisible(false)
						local pActionOne = cc.ScaleTo:create(jindutiaoSpeed, self.m_nowScale, 1)
						local function callback() self:xlUpAction() end
						local func = cc.CallFunc:create(callback)
						local action = cc.Sequence:create(pActionOne, func)
						local oldScaleX = 0
						if tonumber(self.m_heroInfo.propertyList[self.m_cellIndex].maxvalue) ~= 0 then
							oldScaleX = tonumber(self.m_heroInfo.propertyList[self.m_cellIndex].value) / tonumber(self.m_heroInfo.propertyList[self.m_cellIndex].maxvalue)
						end
						self.m_OriginValue = oldScaleX
		    			oldScaleX = math.max(0,math.min(1,oldScaleX))
		    			self.spr_jindutiaoBlue:setScaleX(oldScaleX)
		    			self.spr_jindutiaoGreen:setScaleX(oldScaleX)
		    			self.spr_jindutiaoGreen:stopAllActions()

			    		if HeroXLType.HeroXLLock ~= self.xlType then
							self.spr_jindutiaoGreen:runAction(pActionOne)
						else
							self.spr_jindutiaoGreen:setScaleX(self.m_nowScale)
						end
						local delta = tonumber(self.m_heroInfo.canbackrefinepropertylist[self.m_cellIndex].value) - tonumber(self.m_heroInfo.propertyList[self.m_cellIndex].value)
						delta = string.format("%.2f",delta)
						hyperText = hyperText.."<c 00ff00ff>(+"..delta
			            if show == "0" then
			                hyperText = hyperText.."%"
			            end
			            hyperText = hyperText..")"
		    		elseif tonumber(self.m_heroInfo.canbackrefinepropertylist[self.m_cellIndex].value) < tonumber(self.m_heroInfo.propertyList[self.m_cellIndex].value) then--降
		    			local oldScaleX = 0 
		    			if tonumber(self.m_heroInfo.propertyList[self.m_cellIndex].maxvalue) ~= 0 then
		    				oldScaleX = tonumber(self.m_heroInfo.propertyList[self.m_cellIndex].value) / tonumber(self.m_heroInfo.propertyList[self.m_cellIndex].maxvalue)
		    			end
		    			oldScaleX = math.max(0,math.min(1,oldScaleX))		    			
						self.m_OriginValue = oldScaleX
			    		self.spr_jindutiaoGreen:setVisible(false)
		    			self.spr_jindutiaoRed:setVisible(true)
		    			self.spr_jindutiaoBlue:setScaleX(oldScaleX)
		    			self.spr_jindutiaoRed:setPositionX(self.spr_jindutiaoBlue:getPositionX() + self.spr_jindutiaoBlue:getContentSize().width * self.spr_jindutiaoBlue:getScaleX())
		    			self.spr_jindutiaoRed:setScaleX(0)
						local function callback() self:xlDonwAction() end
						local func = cc.CallFunc:create(callback)
						local action = cc.Sequence:create(pActionOne, func)
						local delta = tonumber(self.m_heroInfo.canbackrefinepropertylist[self.m_cellIndex].value) - tonumber(self.m_heroInfo.propertyList[self.m_cellIndex].value)
					    local pActionOne = cc.ScaleTo:create(jindutiaoSpeed,  - delta / self.m_heroInfo.propertyList[self.m_cellIndex].maxvalue, 1)
					    self.spr_jindutiaoRed:stopAllActions()
					    if HeroXLType.HeroXLLock ~= self.xlType then
					    	self.spr_jindutiaoRed:runAction(pActionOne)
					    else
					    	self.spr_jindutiaoRed:setScaleX(- delta / self.m_heroInfo.propertyList[self.m_cellIndex].maxvalue)
					    end

						delta = string.format("%.2f",delta)
						hyperText = hyperText.."<c ff0000ff>("..delta
			            if show == "0" then
			                hyperText = hyperText.."%"
			            end
			            hyperText = hyperText..")"
					else
						self.m_OriginValue = self.m_nowScale
						if self.m_heroInfo.propertyList[self.m_cellIndex].value < self.m_heroInfo.propertyList[self.m_cellIndex].maxvalue then
						    hyperText = hyperText.."<c 00ff00ff>+0.00"
				            if show == "0" then
				                hyperText = hyperText.."%"
				            end
				        else
		        			hyperText = hyperText..getLang("169814")				        	
						end
						self.spr_jindutiaoBlue:setScaleX(self.m_nowScale)
		    		end
		    	else
					self.m_OriginValue = self.m_nowScale
		    		if self.m_heroInfo.propertyList[self.m_cellIndex].value == self.m_heroInfo.propertyList[self.m_cellIndex].maxvalue then
		        		hyperText = hyperText..getLang("169814")
		        	end
		    		self.spr_jindutiaoBlue:setScaleX(self.m_nowScale)
			    end
			elseif self.xlType == HeroXLType.HeroXLBack then
				local origionValue = dataListActionTable[self.m_cellIndex]
				if origionValue then
					if origionValue > self.m_nowScale then--降
						self.spr_jindutiaoBlue:setScaleX(self.m_nowScale)
						self.spr_jindutiaoRed:setVisible(true)
						self.spr_jindutiaoGreen:setVisible(false)
						self.spr_jindutiaoRed:setAnchorPoint(cc.p(0,0.5))
						self.spr_jindutiaoRed:setScaleX((origionValue - self.m_nowScale))
						self.spr_jindutiaoRed:setPositionX(self.spr_jindutiaoBlue:getPositionX() + self.spr_jindutiaoBlue:getContentSize().width * self.spr_jindutiaoBlue:getScaleX())
						local pActionOne = cc.ScaleTo:create(jindutiaoSpeed, 0, 1)
						local function callback() self:xlUpAction() end
						local func = cc.CallFunc:create(callback)
						local action = cc.Sequence:create(pActionOne, func)
						self.spr_jindutiaoRed:stopAllActions()
						self.spr_jindutiaoRed:runAction(action)
					else--升
						self.spr_jindutiaoRed:setVisible(false)
						self.spr_jindutiaoGreen:setVisible(true)
						self.spr_jindutiaoGreen:setScaleX(self.m_nowScale)
						self.spr_jindutiaoBlue:setScaleX(origionValue)
						local pActionOne = cc.ScaleTo:create(jindutiaoSpeed, self.m_nowScale, 1)
						self.spr_jindutiaoBlue:stopAllActions()
						self.spr_jindutiaoBlue:runAction(pActionOne)
					end
				end

	    		if self.m_heroInfo.propertyList[self.m_cellIndex].value == self.m_heroInfo.propertyList[self.m_cellIndex].maxvalue then
	        		hyperText = hyperText..getLang("169814")
	        	end
		    else 
		    	self.spr_jindutiaoBlue:setScaleX(self.m_nowScale)
		    end
		    local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(600,0),false,true)
		    dateLabel:setAnchorPoint(cc.p(1,0.5))
		    self.node_contentNum:addChild(dateLabel)
		    if self.m_OriginValue then
		    	dataListActionTable[self.m_cellIndex] = self.m_OriginValue
		    end
		end
	else--未解锁
		self.node_lock:setVisible(true)
		self.node_unlock:setVisible(false)
		-- self.node_lockCanNotActive:setVisible(false)
		self.m_lockNode:setVisible(true)
		local unlockLevel = string.split(self.m_heroInfo.unlock_level,"|")--1;5|2;15|3;25
		if unlockLevel and #unlockLevel > 0 and unlockLevel[self.m_cellIndex] then
			-- self.node_lockCanNotActive:setVisible(true)
			self.m_lockNode:setVisible(false)
			local unlockLevel1 = string.split(unlockLevel[self.m_cellIndex],";")--"3;10"
			if unlockLevel1 and #unlockLevel1 and unlockLevel1[2] then
				self.txt_levelNeed:setString(getLang("169777",unlockLevel1[2]))
				self.txt_levelNeed:setColor(cc.c3b(201,10,53))
				local pic = CCCommonUtilsForLua:call("getIcon", self.m_unlockGoodsId)
	            local spr = CCLoadSprite:createSprite(pic)
	            CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 44, true)
	            self.node_goods:removeAllChildren()
	            self.node_goods:addChild(spr)
				self.m_btnUnlock:setVisible(unloclNum+1 == self.m_cellIndex)
				local fragmentInfo = ToolController:call("getToolInfoForLua", tonumber(self.m_unlockGoodsId))
	            if fragmentInfo == nil then
	                MyPrint("fragmentInfo getToolInfo fail with itemId "..tostring(self.m_unlockGoodsId))
	                self.m_nowUnlockGoodsNum = 0
	            else
	                self.m_nowUnlockGoodsNum = fragmentInfo:call("getCNT")                
	            end
	            if self.m_heroInfo.unlock_goods_num then -- 1;0|2;1|3;10	
	            	local unlockgoodsnumber = string.split(self.m_heroInfo.unlock_goods_num,"|")            	
	            	if unlockgoodsnumber and #unlockgoodsnumber > 0 and unlockgoodsnumber[self.m_cellIndex] then
	            		local maxgoodsnum = string.split(unlockgoodsnumber[self.m_cellIndex],";")
	            		if maxgoodsnum and #maxgoodsnum > 0 and maxgoodsnum[2] then
				    		self.m_maxUnlockGoodsNum = tonumber(maxgoodsnum[2])
				    	end
				    end
	            end  
	            local hyperText = ""
	            if tonumber(self.m_nowUnlockGoodsNum) >= tonumber(self.m_maxUnlockGoodsNum) then
					hyperText = "<c 00ff00ff>"..self.m_nowUnlockGoodsNum.."/<c 949494ff>"..self.m_maxUnlockGoodsNum
	            else
					hyperText = "<c ff0000ff>"..self.m_nowUnlockGoodsNum.."/<c 949494ff>"..self.m_maxUnlockGoodsNum
	            end
				if tonumber(unlockLevel1[2]) <= tonumber(self.m_heroInfo.level) and tonumber(self.m_nowUnlockGoodsNum) >= tonumber(self.m_maxUnlockGoodsNum) then
					self.txt_canActive1:setString(getLang("683687",unlockLevel1[2]))
					self.node_lockCanNotActive:setVisible(false)
					self.node_lockCanActive:setVisible(true)
					self.txt_levelNeed:setColor(cc.c3b(201,10,53))
					self.m_btnUnlock:setEnabled(true)
					self.m_nodeNeed:setVisible(self.m_maxUnlockGoodsNum > 0)
					self.txt_canActive1:setPositionY(self.m_maxUnlockGoodsNum == 0 and 55 or 76.1)
				else
					self.node_lockCanNotActive:setVisible(true)
					self.node_lockCanActive:setVisible(false)
					self.m_btnUnlock:setEnabled(false)
				end
			        hyperText = "<s 18>"..hyperText
			    local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(600,0),false,false)
			    dateLabel:setAnchorPoint(cc.p(0,0.5))
				self.node_goodsNum:removeAllChildren()
			    self.node_goodsNum:addChild(dateLabel)
			end
		end
		--锁定星星
		if self.m_heroInfo.unlock_star then
			local  unlockStar = string.split(self.m_heroInfo.unlock_star,"|")--1;5|2;15|3;25
			if unlockStar and #unlockStar > 0 and unlockStar[self.m_cellIndex] and  CCCommonUtilsForLua:isFunOpenByKey("star_up") == true then
				local unlockStar1 = string.split(unlockStar[self.m_cellIndex],";")--"3;10"
				local _unlockStar = tonumber(unlockStar1[2]) or 0
				local _heroStar = tonumber(self.m_heroInfo.star) or 0
				if unlockStar1 and #unlockStar1 and unlockStar1[2] then
					local showUnLockStatus = true
					if self.m_cellIndex > 2 and unlockStar1[2]=='1' then
						showUnLockStatus = false
					end

					if showUnLockStatus then
						self.m_lockNode:setVisible(false)
						-- self.node_lockCanNotActive:setVisible(true)
						self.txt_levelNeed:setString(getLang("169868",unlockStar1[2]))
						self.txt_levelNeed:setColor(cc.c3b(201,10,53))
						local pic = CCCommonUtilsForLua:call("getIcon", self.m_unlockGoodsId)
						local spr = CCLoadSprite:createSprite(pic)
						CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 44, true)
						self.node_goods:removeAllChildren()
						self.node_goods:addChild(spr)
	
						local fragmentInfo = ToolController:call("getToolInfoForLua", tonumber(self.m_unlockGoodsId))
						if fragmentInfo == nil then
							MyPrint("fragmentInfo getToolInfo fail with itemId "..tostring(self.m_unlockGoodsId))
							self.m_nowUnlockGoodsNum = 0
						else
							self.m_nowUnlockGoodsNum = fragmentInfo:call("getCNT")                
						end
						if self.m_heroInfo.unlock_goods_num then -- 1;0|2;1|3;10	
							local unlockgoodsnumber = string.split(self.m_heroInfo.unlock_goods_num,"|")            	
							if unlockgoodsnumber and #unlockgoodsnumber > 0 and unlockgoodsnumber[self.m_cellIndex] then
								local maxgoodsnum = string.split(unlockgoodsnumber[self.m_cellIndex],";")
								if maxgoodsnum and #maxgoodsnum > 0 and maxgoodsnum[2] then
									self.m_maxUnlockGoodsNum = tonumber(maxgoodsnum[2])
								end
							end
						end  
						local hyperText = ""
						if tonumber(self.m_nowUnlockGoodsNum) >= tonumber(self.m_maxUnlockGoodsNum) then
							hyperText = "<c 00ff00ff>"..self.m_nowUnlockGoodsNum.."/<c 949494ff>"..self.m_maxUnlockGoodsNum
						else
							hyperText = "<c ff0000ff>"..self.m_nowUnlockGoodsNum.."/<c 949494ff>"..self.m_maxUnlockGoodsNum
						end
	
							hyperText = "<s 18>"..hyperText
						local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(600,0),false,false)
						dateLabel:setAnchorPoint(cc.p(0,0.5))
						self.node_goodsNum:removeAllChildren()
						self.node_goodsNum:addChild(dateLabel)
						self.m_btnUnlock:setVisible(unloclNum+1 == self.m_cellIndex)
						if _unlockStar <= _heroStar and tonumber(self.m_nowUnlockGoodsNum) >= tonumber(self.m_maxUnlockGoodsNum) then
							self.txt_canActive1:setString(getLang("683688", _unlockStar))
							self.node_lockCanNotActive:setVisible(false)
							self.node_lockCanActive:setVisible(true)
							self.txt_levelNeed:setColor(cc.c3b(201,10,53))
							self.m_btnUnlock:setEnabled(true)
							self.m_nodeNeed:setVisible(self.m_maxUnlockGoodsNum > 0)
							self.txt_canActive1:setPositionY(self.m_maxUnlockGoodsNum == 0 and 55 or 76.1)
						else
							self.node_lockCanNotActive:setVisible(true)
							self.node_lockCanActive:setVisible(false)
							self.m_btnUnlock:setEnabled(false)
						end
					end
				end
			end
		end

		--锁定觉醒等级
		if self.m_heroInfo.unlock_awaken_level then
			local  unlockAwakenLevel = string.split(self.m_heroInfo.unlock_awaken_level,"|")--1;-1|2;-1|3;-1|4:1|5:1
			if unlockAwakenLevel and #unlockAwakenLevel > 0 and unlockAwakenLevel[self.m_cellIndex] and CCCommonUtilsForLua:isFunOpenByKey("hero_awaken") == true then
				local unlockAwakenLevel1 = string.split(unlockAwakenLevel[self.m_cellIndex],";")--"4;1"
				local _unlockAwakenLevel = tonumber(unlockAwakenLevel1[2]) or -1
				local _heroAwakenLevel = tonumber(self.m_heroInfo.awakeLevel) or -1
				if unlockAwakenLevel1 and #unlockAwakenLevel1 and unlockAwakenLevel1[2] then
					local showUnLockStatus = true
					if unlockAwakenLevel1[2]=='-1' then
						showUnLockStatus = false
					end
					if showUnLockStatus then
						self.m_lockNode:setVisible(false)
						-- self.node_lockCanNotActive:setVisible(true)
						if unlockAwakenLevel1[2] == 0 then
							self.txt_levelNeed:setString(getLang("683487"))
						else
							self.txt_levelNeed:setString(getLang("683493",unlockAwakenLevel1[2]))
						end
						
						self.txt_levelNeed:setColor(cc.c3b(201,10,53))
						local pic = CCCommonUtilsForLua:call("getIcon", self.m_unlockGoodsId)
						local spr = CCLoadSprite:createSprite(pic)
						CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 44, true)
						self.node_goods:removeAllChildren()
						self.node_goods:addChild(spr)
	
						local fragmentInfo = ToolController:call("getToolInfoForLua", tonumber(self.m_unlockGoodsId))
						if fragmentInfo == nil then
							MyPrint("fragmentInfo getToolInfo fail with itemId "..tostring(self.m_unlockGoodsId))
							self.m_nowUnlockGoodsNum = 0
						else
							self.m_nowUnlockGoodsNum = fragmentInfo:call("getCNT")                
						end
						if self.m_heroInfo.unlock_goods_num then -- 1;0|2;1|3;10	
							local unlockgoodsnumber = string.split(self.m_heroInfo.unlock_goods_num,"|")            	
							if unlockgoodsnumber and #unlockgoodsnumber > 0 and unlockgoodsnumber[self.m_cellIndex] then
								local maxgoodsnum = string.split(unlockgoodsnumber[self.m_cellIndex],";")
								if maxgoodsnum and #maxgoodsnum > 0 and maxgoodsnum[2] then
									self.m_maxUnlockGoodsNum = tonumber(maxgoodsnum[2])
								end
							end
						end  
						local hyperText = ""
						if tonumber(self.m_nowUnlockGoodsNum) >= tonumber(self.m_maxUnlockGoodsNum) then
							hyperText = "<c 00ff00ff>"..self.m_nowUnlockGoodsNum.."/<c 949494ff>"..self.m_maxUnlockGoodsNum
						else
							hyperText = "<c ff0000ff>"..self.m_nowUnlockGoodsNum.."/<c 949494ff>"..self.m_maxUnlockGoodsNum
						end
	
							hyperText = "<s 18>"..hyperText
						local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(600,0),false,false)
						dateLabel:setAnchorPoint(cc.p(0,0.5))
						self.node_goodsNum:removeAllChildren()
						self.node_goodsNum:addChild(dateLabel)
						self.m_btnUnlock:setVisible(unloclNum+1 == self.m_cellIndex)
						if _unlockAwakenLevel <= _heroAwakenLevel and tonumber(self.m_nowUnlockGoodsNum) >= tonumber(self.m_maxUnlockGoodsNum) then
							local lvStr = _unlockAwakenLevel == 0 and "683689" or "683690"
							self.txt_canActive1:setString(getLang(lvStr, _unlockAwakenLevel))
							self.node_lockCanNotActive:setVisible(false)
							self.node_lockCanActive:setVisible(true)
							self.txt_levelNeed:setColor(cc.c3b(201,10,53))
							self.m_btnUnlock:setEnabled(true)
							self.m_nodeNeed:setVisible(self.m_maxUnlockGoodsNum > 0)
							self.txt_canActive1:setPositionY(self.m_maxUnlockGoodsNum == 0 and 55 or 76.1)
						else
							self.node_lockCanNotActive:setVisible(true)
							self.node_lockCanActive:setVisible(false)
							self.m_btnUnlock:setEnabled(false)
						end
					end
				end
			end
		end
	end
end

function HeroXLViewCell:afterPay()
	self:refreshCell()
end

function HeroXLViewCell:onEnter()
	registerScriptObserver(self, self.afterPay, PAYMENT_COMMAND_RETURN)
end

function HeroXLViewCell:onExit()
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end
------------------------------------------ HeroXLViewCell End --------------------------------------------

------------------------------------------ HeroXLView Start --------------------------------------------
function HeroXLView:create(params)
	local view = HeroXLView.new()
    Drequire("game.hero.NewUI_v2.HeroXLView_ui"):create(view, 0)
	if view:initView(params) == false then
		return nil
	end
  	return view
end

function HeroXLView:initView(params)
    self.m_heroId = params.heroId
    self.params = params
    self.sokControl = require('game.swordOfKnight.SwordOfKnightController').getInstance()

    -- 【awen】非pad版上移底部按钮，解决iPhoneX上底部按钮不能点
    if not CCCommonUtilsForLua:call("isIosAndroidPad") then
    	local offset = 40
	    local y = self.ui.node_Bottom:getPositionY()
	    self.ui.node_Bottom:setPositionY(y + offset)

	    local infosize = self.ui.m_infoList:getContentSize()
	    self.ui.m_infoList:setContentSize(infosize.width, infosize.height - offset)
	    self.ui.m_infoList:setPositionY(self.ui.m_infoList:getPositionY() + offset)

	    self.ui.m_frontBg:setPositionY(self.ui.m_frontBg:getPositionY() + offset)
	    self.ui.m_cornerLB:setPositionY(self.ui.m_cornerLB:getPositionY() + offset)
	    self.ui.m_cornerRB:setPositionY(self.ui.m_cornerRB:getPositionY() + offset)
	end

  	local scrollView = cc.ScrollView:create()
    if scrollView ~= nil then
        scrollView:setViewSize(self.ui.m_infoList:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.ui.m_infoList:addChild(scrollView);
    end
    self.scrollView = scrollView

  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:initSX()
    self:initXL()
    XLFreePosX = self.ui.txt_btnGoldNum:getPositionX()
    XLFreePosY = self.ui.txt_btnGoldNum:getPositionY()
    return true
end

function HeroXLView:initXL(  )
	self.ui.btn_XL:setEnabled(false)
	self.ui.btn_SX:setEnabled(true)    
  	self.ui.node_XL:setPositionX(320)
  	self.ui.node_SX:setPositionX(9999)
  	self.ui.node_XL:setVisible(true)
  	self.ui.node_SX:setVisible(true)
	local name = getLang("169776")--169776=属性类型列表
	local hyperText = string.format("<s 18><c ECDCAAFF><h %s@1>", name)
    local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(600,0),true,false)
    local widthLabel = cc.LabelTTF:create(name, "Helvetica", 18)
    dateLabel:setAnchorPoint(cc.p(0.5,0.5))
    self.ui.node_hyperTitle:addChild(dateLabel)
    self.ui.node_hyperTitle:setPositionX(self.ui.m_listBookSprite:getContentSize().width / 2)
    self.ui.m_listBookSprite:setPositionX(-(widthLabel:getContentSize().width / 2 - 10))
    local function onRegisterHyper(rf)
        self:onClickXLPopUp(rf)
    end
    local handlerSetHyperlinkPrison = self:registerHandler(onRegisterHyper)
    dateLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlinkPrison)
end

function HeroXLView:initSX(  )
	local heroList = HeroManager.getHeroInfo()
	self.m_heroInfo = {}
    self.m_heroInfo = heroList[self.m_heroId]
	if self.m_heroInfo == nil then
		return
	end
    --读取前台表
    local xmlData = CCCommonUtilsForLua:getGroupByKey("general_random_effect")
    for k,v in pairs(xmlData) do
        if tonumber(v.general_id) == tonumber(self.m_heroId) then
            dataList[k] = {name = getLang(v.name), itemId = k, max = v.max, show = v.show ,buff = v.buff}
        end
    end
	--list2
    local xmlData = CCCommonUtilsForLua:getGroupByKey("general_detail")
    local sortData = {}
    for k,v in pairs(xmlData) do
        table.insert(sortData,{itemId = k, order = v.order})
    end
    function sortByOrder(a, b)
        return tonumber(a.order) < tonumber(b.order)
    end
    table.sort(sortData, sortByOrder)
	local scrollView = cc.ScrollView:create()
    if scrollView ~= nil then
        scrollView:setViewSize(self.ui.node_XL_List2:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

        local cH = self.ui.node_XL_List2:getContentSize().height
        local height = 0
        local mainNode = cc.Node:create();
        for i,v in ipairs(sortData) do
        	--name
        	local name = CCCommonUtilsForLua:call("getPropById", v.itemId, "name")
    		local nameStr = getLang(name)
    		--num
    		local effect = CCCommonUtilsForLua:call("getPropById", v.itemId, "effect")
		    local show = CCCommonUtilsForLua:call("getPropById", v.itemId, "show")
		    local buff = CCCommonUtilsForLua:call("getPropById", v.itemId, "buff")

		    local num = 0
		    local heroEffect = HeroManager.getHeroEffectInfo(self.m_heroId)
		    local now = LuaController:call("getTimeStamp")
		    local effecTable = string.split(effect, "|")
		    if heroEffect ~= nil then
		        for i,v in ipairs(effecTable) do
		            local effId = v
		            local tmp = string.split(effId, ";")
		            if #tmp > 0 then
		                local effId = tmp[1]
		                for i,v in ipairs(heroEffect) do
		                    if effId == tostring(v.effectId) then
		                        local endTime = tonumber(v.endTime)
		                        local effectNum = tonumber(v.effectNum)
		                        if endTime > now then
		                            num = num + effectNum
		                        end
		                    end
		                end
		            end
		        end
		    end     
		    --减去英雄洗练属性
		    if self.m_heroInfo.propertyList and #self.m_heroInfo.propertyList > 0 then
		    	for a,b in pairs(self.m_heroInfo.propertyList) do
		    		if name == CCCommonUtilsForLua:call("getPropById", tostring(b.id), "name") then
		    		end
		    		if name == CCCommonUtilsForLua:call("getPropById", tostring(b.id), "name") and ( num - b.value) >= 0 then
		    			num = num - tonumber(b.value)
		    		end
		    	end
		    end
		    if tonumber(num) ~= 0 then
		        local temp=math.mod(num,1)
			    if temp>0 then
			        num = string.format("%.1f",num)
			    end                
			    tmpStr = ""
			    if buff == "1" then
			        tmpStr = "-"..tostring(num)
			    elseif buff == "2" then
			        tmpStr = "+"..tostring(num)
			    else
			        tmpStr = tostring(num)
			    end
			    if show == "0" then
			        tmpStr = tmpStr.."%"
			    end
	            local cell = NewHeroEffectSXCell:create(nameStr,tmpStr,i==1)
	            if cell then
	                mainNode:addChild(cell)
	                height = height + HeroEffectSX_Cell_Height
	                cell:setPosition(cc.p(0, 0 - height))
	            end
		    end
        end
        scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, height))
        scrollView:setContentSize(CCSize(HeroEffectSX_Cell_Width,height))
        scrollView:setContentOffset(CCPoint(0, cH - height))
        self.ui.node_XL_List2:addChild(scrollView);
    end
end

function HeroXLView:initSokList(  )
	-- 骑士之剑属性
	local heroInfo = HeroManager.getHeroInfoById(self.m_heroId)
	local shisPos = heroInfo:getShisPos()
	local sokModel = self.sokControl:getSOKModel()
	local pros = sokModel:getPartSKnightPros(shisPos)
	local scrollView = cc.ScrollView:create()
	local viewSize = self.ui.node_XL_List3:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    local root = cc.Node:create()
    local height = 0
    for i,v in ipairs(pros) do
    	local config = v.config
    	local nameStr = getLang(config.dialog_id)
    	local tmpStr = sokModel:getValueByValueType(v.value, config.valuetype, config.sign)
    	local cell = NewHeroEffectSXCell:create(nameStr,tmpStr,i==1)
        if cell then
            root:addChild(cell)
            height = height - HeroEffectSX_Cell_Height
            cell:setPosition(cc.p(0, height))
            tmpStr = ''
            if v.add>0 then
            	sokModel:getValueByValueType(v.add, config.valuetype, config.sign)
            end
            cell:adjustSOKPro(tmpStr)
        end
    end
    local contentSize = cc.size(viewSize.width, -height)
    scrollView:addChild(root);
    root:setPosition(cc.p(0, -height))
    scrollView:setContentSize(contentSize)
    scrollView:setContentOffset(CCPoint(0, viewSize.height - contentSize.height))
    self.ui.node_XL_List3:addChild(scrollView);
end

function HeroXLView:refreshView(xlType,isFirstIn)  	
	local heroList = HeroManager.getHeroInfo()
	self.m_heroInfo = {}
    self.m_heroInfo = heroList[self.m_heroId]
	if self.m_heroInfo == nil then
		return
	end
	if self.m_heroInfo.canBack then
		self.ui.node_back:setVisible(true)
	else
		self.ui.node_back:setVisible(false)
	end

	self.m_allGoodsNum = 0 -- 所有的列表5
	self.m_allOpenGoodsNum = 0--所有系统开放的列表3
	self.m_allCanUseNum = 0-- 所有的被打开权限的列表  2
	self.m_allCanNotUseNum = 0-- 所有的未被打开权限的列表  1
	self.m_lockGoodsNum = 0--被打开权限的锁定的列表1
	self.m_notLockGoodsNum = 0--被打开权限的未锁定的列表1
	self.m_allNotMaxNum = 0 -- 未达到洗脸最大值的列表
	self.m_fragmentID = ""
	self.m_heroNowFragment = 0
	
	self.goodsIds = {}
	self.goodsCount = {}
	self.goodsType = {}

	--碎片
	if self.m_heroInfo.need_pieces then
        self.m_heroNeedPieces = string.split(tostring(self.m_heroInfo.need_pieces), ";")
        if table.isNilOrEmpty(self.m_heroNeedPieces) == false then
			
			table.insert(self.goodsIds, self.m_heroNeedPieces[1])
			table.insert(self.goodsType, 0)
			if isFunOpenByKey("general_random_item") then
				if string.isNilOrEmpty(self.m_heroInfo.general_random_normal) == false then
					table.insert(self.goodsIds, self.m_heroInfo.general_random_normal)
					table.insert(self.goodsType, 1)
				end
				if string.isNilOrEmpty(self.m_heroInfo.general_random_special) == false then
					table.insert(self.goodsIds, self.m_heroInfo.general_random_special)
					table.insert(self.goodsType, 2)
				end
			end
			local defGoods = cc.UserDefault:getInstance():getStringForKey("defHeroPurificationGoods", self.m_heroNeedPieces[1])
			local defIndex = 1
			for i,v in ipairs(self.goodsIds or {}) do
				if v == defGoods then
					defIndex = i
				end
				--图标
				setGoodsIcon(self.ui["m_nodeGoodsIcon" .. i], v, 70)

				--数量
				local tInfo = ToolController:call("getToolInfoForLua", atoi(v))
				local count = tInfo and tInfo:call("getCNT") or 0
				table.insert(self.goodsCount, count)
				self.ui["m_goodsCount" .. i]:setString(tostring(count))
			end

			local size = #self.goodsIds
			self.ui.m_nodeGoods2:setVisible(size >= 2)
			self.ui.m_nodeGoods3:setVisible(size >= 3)
            if size == 1 then
				self.ui.m_nodeGoods1:setPositionX(0)
				self.ui.m_nodeSelect1:setVisible(false)
			elseif size == 2 then
				self.ui.m_nodeGoods1:setPositionX(-120)
				self.ui.m_nodeGoods2:setPositionX(120)
			end

            self:selectGoods(defIndex)

            --按钮碎片数量
            if self.m_heroInfo.propertyList then
            	local tempGoodsNum = string.split(tostring(self.m_heroInfo.refine_num),"|")--1;1|2;1|3;1|4;0|5;0
            	if tempGoodsNum and #tempGoodsNum > 0 then
	            	for i,v in ipairs(tempGoodsNum) do
	            		local tempGoodsNum1 = string.split(v,";")
	            		if tempGoodsNum1[2] then
	            			self.m_allGoodsNum = self.m_allGoodsNum + 1
		            		if tonumber(tempGoodsNum1[2]) == 1 then
		            			self.m_allOpenGoodsNum = self.m_allOpenGoodsNum + 1
		            		end
		            	end
	            	end
	            end

            	self.m_allCanUseNum = #self.m_heroInfo.propertyList
            	if self.m_allCanUseNum > 0 then
            		if self:checkNowValueIsMax() then
            			self.ui.btn_XLSX:setEnabled(false)
            			self.ui.btn_XLSX_10:setEnabled(false)
            		else
            			self.ui.btn_XLSX:setEnabled(true)
            			self.ui.btn_XLSX_10:setEnabled(true)
            		end
            		self.ui.btn_XLCT:setEnabled(true)
            	else
            		self.ui.btn_XLSX:setEnabled(false)
            		self.ui.btn_XLSX_10:setEnabled(false)
            		self.ui.btn_XLCT:setEnabled(false)
            	end
            	if self.m_heroInfo.propertyList and #self.m_heroInfo.propertyList > 0 then
	            	for i,v in ipairs(self.m_heroInfo.propertyList) do
	            		if v.isLock then
	            			self.m_lockGoodsNum = self.m_lockGoodsNum + 1
	            		end
            			if tonumber(v.maxvalue) > tonumber(v.value) then
            				self.m_allNotMaxNum = self.m_allNotMaxNum + 1
            			end
	            	end
	            end
		        if self:checkValueIsMax() then
	            	self.m_allNotMaxNum = 0
		        end

            	self.m_notLockGoodsNum = self.m_allCanUseNum - self.m_lockGoodsNum
	            notLockCZNum = self.m_notLockGoodsNum

            	self.m_allCanNotUseNum = self.m_allOpenGoodsNum - self.m_allCanUseNum

            	local refine_effect_money = 0
            	local refine_effect = string.split(self.m_heroInfo.refine_effect,"|")--普通 1;1|2;3|3;5|4;7|5;9
            	if refine_effect and #refine_effect > 0 then
	            	for i,v in ipairs(refine_effect) do
	            		local splitRefine_effect = string.split(v,";")
	            		if splitRefine_effect[1] and tonumber(splitRefine_effect[1]) == self.m_notLockGoodsNum then
	            			refine_effect_money = splitRefine_effect[2]
	            		end
	            	end
	            end

            	local refine_effect_lock_money = 0

            	local refine_effect_lock = string.split(self.m_heroInfo.refine_effect_lock,"|")--锁定 1;5|2;15|3;35|4;75
            	if refine_effect_lock and #refine_effect_lock > 0 then
	            	for i,v in ipairs(refine_effect_lock) do
	            		local splitrefine_effect_lock = string.split(v,";")
	            		if splitrefine_effect_lock[1] and tonumber(splitrefine_effect_lock[1]) == self.m_lockGoodsNum then
	            			refine_effect_lock_money = splitrefine_effect_lock[2]
	            		end
	            	end
	            end

            	local fragmentMoney = refine_effect_lock_money + refine_effect_money
            	self.ui.txt_btnFragmentNum:setString(fragmentMoney)
            	if isFirstIn then
            		lastFragmentNum = fragmentMoney
            	end
            	if GlobalData:call("getPlayerInfo"):getProperty("gold") >= tonumber(fragmentMoney) then
        			self.ui.txt_btnFragmentNum:setColor(cc.c3b(255,233,108))
        		else
        			self.ui.txt_btnFragmentNum:setColor(cc.c3b(255,0,0))
            	end

				self.goodsCost = atoi(self.m_heroInfo.refine_card) * self.m_allNotMaxNum
            	if HeroManager.getRefineCanUseNum() > 0 then--可免费洗练
            		self.ui.node_btnXLSXtxt:setVisible(false)
            		CCCommonUtilsForLua:setButtonTitle(self.ui.btn_XLSX, getLang('103672'))	--103672=免费
            	else
            		CCCommonUtilsForLua:setButtonTitle(self.ui.btn_XLSX, '')
            		self.ui.node_btnXLSXtxt:setVisible(true)
	            	self.ui.txt_btnGoldNum:setString(self.goodsCost)
            		if isFirstIn then
	            		lastGoldNum = self.goodsCost
	            	end
	            	if self.m_heroNowFragment >= self.goodsCost then
	        			self.ui.txt_btnGoldNum:setColor(cc.c3b(255,255,255))
	            	else
	        			self.ui.txt_btnGoldNum:setColor(cc.c3b(255,35,35))
	            	end
            	end

            	if self.m_beTenTimes then
					local need_pieces = 10 * self.goodsCost
					self.ui.txt_btnGoldNum_10:setString(tostring(need_pieces))
					if self.m_heroNowFragment >= need_pieces then
	        			self.ui.txt_btnGoldNum_10:setColor(cc.c3b(255,233,108))
	            	else
	        			self.ui.txt_btnGoldNum_10:setColor(cc.c3b(255,0,0))
	            	end
            	end
            end            
        end
    end

	if self.scrollView ~= nil then
		self.scrollView:getContainer():removeAllChildren()
		local cH = self.ui.m_infoList:getContentSize().height
	    local height = 0
	    local mainNode = cc.Node:create();
	    for i=1,self.m_allGoodsNum do
	    	local tempNowCellIndex = i
	    	local cell = nil	    	
	    	--action	    	
	    	if xlType == HeroXLType.HeroXLActive then
    			cell = HeroXLViewCell:create(i,self.m_heroInfo,self.m_heroId,HeroXLType.HeroXLActive)
	    		if i == #self.m_heroInfo.propertyList then
	    			local skewto1 = cc.ScaleTo:create(0.1, 1,0)
					local skewto2 = cc.ScaleTo:create(0.3, 1, 1)
					local seq = cc.Sequence:create(skewto1,skewto2)
					cell:stopAllActions()
					cell:runAction(seq)
	    		end				
	    	elseif xlType == HeroXLType.HeroXLCZ then
	    		cell = HeroXLViewCell:create(i,self.m_heroInfo,self.m_heroId,HeroXLType.HeroXLCZ)
	    	elseif xlType == HeroXLType.HeroXLSX then
	    		cell = HeroXLViewCell:create(i,self.m_heroInfo,self.m_heroId,HeroXLType.HeroXLSX)
	    		local isMax = false
	    		for a,v in ipairs(valueMostList) do
	    			if tonumber(v) == tempNowCellIndex then
	    				isMax = true
	    			end
	    		end
    			if self.m_heroInfo.propertyList and #self.m_heroInfo.propertyList >= tempNowCellIndex and not isMax then
    				if tonumber(self.m_heroInfo.propertyList[tempNowCellIndex].value) >= tonumber(self.m_heroInfo.propertyList[tempNowCellIndex].maxvalue) then
    					table.insert(valueMostList,tempNowCellIndex)
    				end
		    		if not isMax then
						local skewto1 = cc.ScaleTo:create(0.1, 1,0)
						local skewto2 = cc.ScaleTo:create(0.3, 1, 1)
						local seq = cc.Sequence:create(skewto1,skewto2)
						cell:stopAllActions()
						cell:runAction(seq)
		    		end 
    			end
    		elseif xlType == HeroXLType.HeroXLLock then
    			cell = HeroXLViewCell:create(i,self.m_heroInfo,self.m_heroId,HeroXLType.HeroXLLock)
    		elseif xlType == HeroXLType.HeroXLBack then
    			cell = HeroXLViewCell:create(i,self.m_heroInfo,self.m_heroId,HeroXLType.HeroXLBack)    			
    		else
    			cell = HeroXLViewCell:create(i,self.m_heroInfo,self.m_heroId,HeroXLType.HeroXLOther)
	    	end
	    	mainNode:addChild(cell)
	    	height = height + HeroXLView_Cell_Height
	    	cell:setContentSize(cc.size(640,100))
	    	cell:setPosition(cc.p(cell:getContentSize().width / 2, 0 - height + cell:getContentSize().height / 2))
			cell:ignoreAnchorPointForPosition(false)

	    end
	    self.scrollView:addChild(mainNode);
	    mainNode:setPosition(cc.p(0, height))
	    self.scrollView:setContentSize(CCSize(self.ui.m_infoList:getContentSize().width,height))
	    self.scrollView:setContentOffset(CCPoint(0, cH - height))
	end
	--list1
	if self.ui.node_XL_List1 then
		self.ui.node_XL_List1:removeAllChildren()
	end
	local scrollView = cc.ScrollView:create()
    if scrollView ~= nil and self.m_heroInfo.propertyList and #self.m_heroInfo.propertyList > 0 then
        scrollView:setViewSize(self.ui.node_XL_List1:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

        local cH = self.ui.node_XL_List1:getContentSize().height
        local height = 0
        local mainNode = cc.Node:create();
        for i=1,#self.m_heroInfo.propertyList do
        	--name
			local cellId = tostring(self.m_heroInfo.propertyList[i].id)
			local cellTitle = dataList[cellId].name

			local tmpStr = self.m_heroInfo.propertyList[i].value
			tmpStr = string.format("%.1f",tmpStr)
			local buff = dataList[cellId].buff
			local show = dataList[cellId].show
			if buff == "1" then
                tmpStr = "-"..tostring(tmpStr)
            elseif buff == "2" then
                tmpStr = "+"..tostring(tmpStr)
            else
                tmpStr = tostring(tmpStr)
            end
            if show == "0" then
                tmpStr = tmpStr.."%"
            end
			--create
            local cell = NewHeroEffectSXCell:create(cellTitle,tmpStr,i==1)
            if cell then
                mainNode:addChild(cell)
                height = height + HeroEffectSX_Cell_Height
                cell:setPosition(cc.p(0, 0 - height))
            end
        end

        scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, height))
        scrollView:setContentSize(CCSize(HeroEffectSX_Cell_Width,height))
        scrollView:setContentOffset(CCPoint(0, cH - height))
        self.ui.node_XL_List1:addChild(scrollView);
    end
end

function HeroXLView:selectGoods(index)
	self.m_fragmentID = self.goodsIds[index]
	self.m_heroNowFragment = self.goodsCount[index]
	self.m_goodsType = self.goodsType[index]

	local pic = CCCommonUtilsForLua:call("getIcon", self.m_fragmentID)
	if HeroManager.getRefineCanUseNum() <= 0 then
		setGoodsIcon(self.ui.node_btnFragment, self.m_fragmentID, 30)
	end

	if self.m_beTenTimes then
		setGoodsIcon(self.ui.node_btnFragment_10, self.m_fragmentID, 30)
	end

	if self.goodsCost then
		if self.m_heroNowFragment >= self.goodsCost then
			self.ui.txt_btnGoldNum:setColor(cc.c3b(255,255,255))
		else
			self.ui.txt_btnGoldNum:setColor(cc.c3b(255,35,35))
		end

		if self.m_heroNowFragment >= self.goodsCost * 10 then
			self.ui.txt_btnGoldNum_10:setColor(cc.c3b(255,233,108))
		else
			self.ui.txt_btnGoldNum_10:setColor(cc.c3b(255,0,0))
		end
	end

	self.ui.m_sprSelect1:setVisible(index == 1)
	self.ui.m_sprSelect2:setVisible(index == 2)
	self.ui.m_sprSelect3:setVisible(index == 3)

	cc.UserDefault:getInstance():setStringForKey("defHeroPurificationGoods", self.m_fragmentID)
	cc.UserDefault:getInstance():flush()
end

function HeroXLView:onClickTalent()
	local luaPath = "game.hero.NewUI_v2.HeroTalentView"
    local herotalent = Drequire(luaPath):create(self.m_heroId, "")
    PopupViewController:addPopupInView(herotalent)
end

function HeroXLView:onWearListS(  )
	-- 初始化石中剑列表
	self:initSokList()
end

function HeroXLView:onEnter()
	self:call("showCloseBtn", true)
    self:setTitleName(getLang("102136")) -- 102136=属性

	if CCCommonUtilsForLua:isFunOpenByKey("general_random_effect_10times") then
		local statusMap = GlobalData:call("shared"):getProperty("statusMap")
		if statusMap[509047] then
			self.m_beTenTimes = true
		end
	end
	--dump(self.m_beTenTimes, "self.m_beTenTimes is: ")
	-- 是否显示十连处理
	self:initTenXL()

	self:refreshView(nil,true)

	local function onRefresh( ref )
		self:refreshView(nil,false)
	end
	local handler = self:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_info_refresh")

	local function onRefreshActive( ref )
		self:refreshView(HeroXLType.HeroXLActive,false)
	end
	local handlerActive = self:registerHandler(onRefreshActive)
	CCSafeNotificationCenter:registerScriptObserver(self, handlerActive, "hero_refine_active")
	local function onRefreshCZ( ref )
		self:refreshView(HeroXLType.HeroXLCZ,false)
	end
	local handlerCZ = self:registerHandler(onRefreshCZ)
	CCSafeNotificationCenter:registerScriptObserver(self, handlerCZ, "hero_refine_CZ")
	local function onRefreshSX( ref )
		if HeroManager.getRefineCanUseNum() > 0 then--有免费
			lastGoldNum = 0
		else
			lastGoldNum = tonumber(self.m_heroInfo.refine_card) * self.m_allNotMaxNum
		end
		-- HeroManager.setRefineCanUseNum(HeroManager.getRefineCanUseNum() - 1)
		self:refreshView(HeroXLType.HeroXLSX,false)
	end
	local handlerSX = self:registerHandler(onRefreshSX)
	CCSafeNotificationCenter:registerScriptObserver(self, handlerSX, "hero_refine_SX")
	
	local function onRefreshGB( ref )
		self:onBackClick()
	end
	local handlerGB = self:registerHandler(onRefreshGB)
	CCSafeNotificationCenter:registerScriptObserver(self, handlerGB, "hero_info_onBackPost")

	local function onRefreshLock( ref )
		self:refreshView(HeroXLType.HeroXLLock,false)
	end
	local handlerLock = self:registerHandler(onRefreshLock)
	CCSafeNotificationCenter:registerScriptObserver(self, handlerLock, "hero_info_lock_refresh")

	local function onRefreshBack( ref )
		self:refreshView(HeroXLType.HeroXLBack,false)
	end
	local handlerBack = self:registerHandler(onRefreshBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handlerBack, "hero_info_back_refresh")

	local function onRefreshGBTips( ref )
		local lua_path = "game.hero.NewUI_v2.HeroXLTips"
	    package.loaded[lua_path] = nil
	    
	    local view = require(lua_path):create()
	    PopupViewController:addPopupView(view)
	end
	local handlerGBTips = self:registerHandler(onRefreshGBTips)
	CCSafeNotificationCenter:registerScriptObserver(self, handlerGBTips, "hero_info_onBackTipsPost")

	local heroInfo = HeroManager.getHeroInfoById(self.m_heroId)
	self.ui.m_sokTitle:setVisible(false)
	if false and heroInfo and heroInfo:getShisPos()>-1 then
		local CONST_DATA = Drequire("game.swordOfKnight.models.SwordOfKnightConstData")
		gNotifierCenter:listen(CONST_DATA.NOTIFI.SOKWearListS, self.onWearListS, self)
		local cmdManager = self.sokControl:getSOKCmd()
	    cmdManager:reqSWearList()
	end
end

function HeroXLView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_refresh")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_refine_active")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_refine_SX")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_refine_CZ")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_onBackPost")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_onBackTipsPost")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_lock_refresh")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_back_refresh")
	gNotifierCenter:ignoreScope(self)
	self:call("showCloseBtn", false)
end

function HeroXLView:initTenXL()
	if self.m_beTenTimes then
		self.ui.node_btnXLCT:setPositionX(-180)
		self.ui.node_btnXLSX:setPositionX(180)
		self.ui.node_btnXLSX_10:setPositionX(0)
		self.ui.node_btnXLSX_10:setVisible(true)
	else
		self.ui.node_btnXLCT:setPositionX(-150)
		self.ui.node_btnXLSX:setPositionX(150)   -- 640-155
		self.ui.node_btnXLSX_10:setVisible(false)
	end
end

function HeroXLView:onTouchBegan(x, y)
	return true
end

function HeroXLView:onTouchMoved(x, y)
end

function HeroXLView:onTouchEnded(x, y)
end

function HeroXLView:onXLClick(  )
  	self.ui.node_XL:setPositionX(320)
  	self.ui.node_SX:setPositionX(9999)
  	self.ui.btn_XL:setEnabled(false)
  	self.ui.btn_SX:setEnabled(true)
end

function HeroXLView:onSXClick(  )	
  	self.ui.node_XL:setPositionX(9999)
  	self.ui.node_SX:setPositionX(320)
  	self.ui.btn_XL:setEnabled(true)
  	self.ui.btn_SX:setEnabled(false)
end

function HeroXLView:onBackClick(  )
	HeroManager.heroRefineBack(tonumber(self.m_heroId))
end

function HeroXLView:onBtn10Confirm()
	local tomorrowTime = GlobalDataCtr.getTomorrowTime()
	local oldTime = tonumber(cc.UserDefault:getInstance():getStringForKey("setHeroXLDayTomorrowTime", ""))

	if not oldTime or oldTime ~= tomorrowTime then
		-- 无数据，返回空表
		cc.UserDefault:getInstance():setStringForKey("setHeroXLDayTomorrowTime", tostring(tomorrowTime))
		local needNum = (tonumber(self.m_heroInfo.refine_card) * self.m_allNotMaxNum) * 10
		local view = YesNoDialog:show(getLang("9400934", needNum), function()
				self:sureToXLSX1(10)
			end)
		YesNoDialog:showCancelButton(view)
		return
	end
	self:sureToXLSX1(10)
end

function HeroXLView:onClickBtn10()
	if self.m_heroNowFragment < (atoi(self.m_heroInfo.refine_card) * self.m_allNotMaxNum) * 10 then
		if CCCommonUtilsForLua:call("isFunOpenByKey", "general_sale") == false then
            LuaController:call("openBagView",1)
        else
            if CCCommonUtilsForLua:isFunOpenByKey("hero_get") then
                -- 是否使用新的获取更多来显示
				local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_fragmentID, self.m_heroId)
				if view then
					PopupViewController:addPopupView(view)
				else
					LuaController:flyHint("", "", getLang("102198"))--102198=道具不足
				end
            else
                package.loaded["game.hero.HeroBuyFragmentView"] = nil
                local HeroBuyFragmentView = require("game.hero.HeroBuyFragmentView")
                local useItemView = HeroBuyFragmentView:create(self.m_heroId)
                PopupViewController:addPopupInView(useItemView)    
            end
        end
	else--数量够
		if lastGoldNum and atoi(self.m_heroInfo.refine_card) * self.m_allNotMaxNum ~= lastGoldNum and HeroManager.getRefineCanUseNum() <= 0 and not self:checkNowValueIsMax() and not self:checkValueIsMax() then--数量变化了
			YesNoDialog:call("show", getLang("169812",self.m_notLockGoodsNum,self.ui.txt_btnGoldNum_10:getString(),CCCommonUtilsForLua:call("getNameById", self.m_fragmentID)), 
				cc.CallFunc:create(function() 
					self:onBtn10Confirm() 
				end))
		else
			self:onBtn10Confirm()
		end
	end
end

function HeroXLView:onClickBtnSingle()
	if HeroManager.getRefineCanUseNum() > 0 then--可免费洗练 
		self:onBtn1Confirm(true)
	else
		if self.m_heroNowFragment < (tonumber(self.m_heroInfo.refine_card) * self.m_allNotMaxNum) then
			if CCCommonUtilsForLua:call("isFunOpenByKey", "general_sale") == false then
	            LuaController:call("openBagView",1)
	        else
	            if CCCommonUtilsForLua:isFunOpenByKey("hero_get") then
	                -- 是否使用新的获取更多来显示
	                local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_fragmentID, self.m_heroId)
					if view then
						PopupViewController:addPopupView(view)
					else
						LuaController:flyHint("", "", getLang("102198"))--102198=道具不足
					end
	            else
	                package.loaded["game.hero.HeroBuyFragmentView"] = nil
	                local HeroBuyFragmentView = require("game.hero.HeroBuyFragmentView")
	                local useItemView = HeroBuyFragmentView:create(self.m_heroId)
	                PopupViewController:addPopupInView(useItemView)
	            end
	        end
		else--数量够
			if lastGoldNum and tonumber(self.m_heroInfo.refine_card) * self.m_allNotMaxNum ~= lastGoldNum and HeroManager.getRefineCanUseNum() <= 0 and not self:checkNowValueIsMax() and not self:checkValueIsMax() then--数量变化了
				YesNoDialog:call("show", getLang("169812",self.m_notLockGoodsNum,self.ui.txt_btnGoldNum:getString(),CCCommonUtilsForLua:call("getNameById", self.m_fragmentID)), 
					cc.CallFunc:create(function()
						self:onBtn1Confirm()
					end))
			else
				self:onBtn1Confirm()
			end
		end
	end
end

function HeroXLView:onBtn1Confirm( isFree )
	if self.m_heroInfo.growvalue then
		self.m_heroInfo.growvalue = false
	    local saveTime = cc.UserDefault:getInstance():getStringForKey("HERO_XL_TIPS", "")
	    if saveTime ~= "" then
	        saveTime = tonumber(saveTime)
	        local curTime = getWorldTime()
	        if curTime > saveTime then
				CCSafeNotificationCenter:postNotification("hero_info_onBackTipsPost")
			else
				self:sureToXLSX1(nil, isFree)
			end
		else
			CCSafeNotificationCenter:postNotification("hero_info_onBackTipsPost")
		end
	else	
		self:sureToXLSX1(nil, isFree)
	end
end

function HeroXLView:sureToXLSX1(times, isFree)
	times = times or 1
	if self:checkValueIsMax() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("169801"))--169801=恭喜您所有洗炼属性均已达到最大值，不用继续洗炼啦
		return
	end
	HeroManager.heroRefineSX(atoi(self.m_heroId), times, self.m_goodsType, isFree)
end

function HeroXLView:checkValueIsMax(  )
	local isMax = false
    if self.m_heroInfo.canbackrefinepropertylist and #self.m_heroInfo.canbackrefinepropertylist > 0 then 
    	isMax = true
        for i,v in ipairs(self.m_heroInfo.canbackrefinepropertylist) do
        	if v.maxvalue ~= v.value then
        		isMax = false
        		break
        	end
        end
    end
    return isMax
end

function HeroXLView:checkNowValueIsMax(  )
	local isMax = false
    if self.m_heroInfo.propertyList and #self.m_heroInfo.propertyList > 0 then 
    	isMax = true
        for i,v in ipairs(self.m_heroInfo.propertyList) do
        	if v.maxvalue ~= v.value then
        		isMax = false
        		break
        	end
        end
    end
    return isMax
end

function HeroXLView:sureToXLCT(  )
	--重复属性
	local isRepeat = false
	if #self.m_heroInfo.propertyList > 1 then
		for i=1,#self.m_heroInfo.propertyList do
			for j=(i + 1),#self.m_heroInfo.propertyList do
				if self.m_heroInfo.propertyList[i].id == self.m_heroInfo.propertyList[j].id and not(self.m_heroInfo.propertyList[i].isLock and self.m_heroInfo.propertyList[j].isLock) then
					isRepeat = true
					break
				end
			end
		end
	end
		
	if isRepeat then--重复属性提示
		YesNoDialog:call("show", getLang("169813"), cc.CallFunc:create(function() self:sureToXLCT1() end))
	else
		self:sureToXLCT1()
	end
end

function HeroXLView:sureToXLCT1(  )
	lastFragmentNum = tonumber(self.ui.txt_btnFragmentNum:getString())
	HeroManager.heroRefineCZ(tonumber(self.m_heroId))
end

-- 点击金币刷新
function HeroXLView:onClickBtnGoldRefresh(  )
	local needGold = atoi(self.ui.txt_btnFragmentNum:getString())
	if GlobalData:call("getPlayerInfo"):getProperty("gold") < needGold then--数量不够
		local dict = CCDictionary:create()
    	dict:setObject(CCString:create("GoldExchangeView_NEW"), "name")
    	LuaController:call("openPopViewInLua", dict)
	else
		if lastFragmentNum and needGold ~= lastFragmentNum then--数量变化了
			YesNoDialog:call("show", getLang("169811",self.m_lockGoodsNum,self.ui.txt_btnFragmentNum:getString()), cc.CallFunc:create(function() self:sureToXLCT() end))
		else
			self:sureToXLCT()
		end	
	end
end

-- 点击属性列表
function HeroXLView:onClickXLPopUp(  )
    local view = Drequire("game.hero.NewUI_v2.HeroXLPopUpView"):create(self.m_heroId, 0)
    PopupViewController:addPopupView(view)
end

-- 点击概率
function HeroXLView:onClickRateInfo(  )
    local view = Drequire("game.hero.NewUI_v2.HeroXLPopUpView"):create(self.m_heroId, 1)
    PopupViewController:addPopupView(view)
end

-- 点击碎片道具
function HeroXLView:onClickBtnGoods(btn)
	if CCCommonUtilsForLua:call("isFunOpenByKey", "general_sale") == false then
        LuaController:call("openBagView",1)
    else
        if CCCommonUtilsForLua:isFunOpenByKey("hero_get") then
            -- 是否使用新的获取更多来显示
            local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
			local goodsId = self.goodsIds[btn:getTag()]
            PopupViewController:addPopupView(ItemGetMethodView:create(goodsId, self.m_heroId))
        else
            package.loaded["game.hero.HeroBuyFragmentView"] = nil
            local HeroBuyFragmentView = require("game.hero.HeroBuyFragmentView")
            local useItemView = HeroBuyFragmentView:create(self.m_heroId)
            PopupViewController:addPopupInView(useItemView)    
        end
    end
end

function HeroXLView:onClickBtnSelect(btn)
    local index = btn:getTag()
	self:selectGoods(index)
end

-- -----------------------------------
return HeroXLView
