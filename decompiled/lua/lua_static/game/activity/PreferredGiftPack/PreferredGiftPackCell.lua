--欢乐招财猫

local PreferredGiftPackCell = class("PreferredGiftPackCell",function()
    return cc.Layer:create()
end)

local PreferredGiftItemCell = class("PreferredGiftItemCell", cc.Layer)

local PreferredGiftPackCtl = require("game.activity.PreferredGiftPack.PreferredGiftPackCtl").getInstance()

function PreferredGiftPackCell:create(index,params,isAction)
  local view = PreferredGiftPackCell:new()
  local ccb =  "PreferredGiftPackCell_"..index..".ccbi"
  utils.getExtendClass( "Template_ui" ):create(view,ccb,0,nil,true,{"onButtonBuy"})
  if view:initView(index,params,isAction) == false then
    return nil
  end
  return view
end

function PreferredGiftPackCell:initView(index,params,isAction)
    
  self.params = params
  self.index = index
  self.isAction = isAction
  self.ui.m_pLabelDiscount:setString(self.params.percent.."%")
  self.ui.m_pLabelGold:setString(self.params.gold_doller)
   
  self.m_itemListTbl,exItems = LibaoCommonFunc.getGoldItemList_modifyLibaoV1(self.params, true)

  local goldWidth = self.ui.m_pLabelGold:getContentSize().width
  local pox = -(goldWidth + 51) / 2 + 51 
  self.ui.m_pNodeGold:setPositionX(pox)
  
  self.isBuy =  PreferredGiftPackCtl:checkGiftPackMax(self.params)
   
  self.sp_effect = nil 
  self:setAlreadyBuy(self.isBuy)
--   if self.isBuy then 

--      -- self:setAllSpritesToGray(self.ui.m_pNodeRoot)
--   end 
 
  self:setExItems(exItems)
   
  --self.ui.m_pControlBuy:setEnabled(not self.isBuy)

  self:setButtonString()

  self:initTableView()
  
  local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)	

  return true
end

function PreferredGiftPackCell:setAlreadyBuy(flag)
    
    for idx = 1,6 do 
        if self.ui["alreadyBuy"..idx] then 
            self.ui["alreadyBuy"..idx]:setVisible(flag)
        end 
    end 
end 
function PreferredGiftPackCell:onEnter()
  -- self:setAllSpritesToGray(self.ui.m_pNodeRoot)
end 

function PreferredGiftPackCell:onExit()
end 

function PreferredGiftPackCell:setAllSpritesToGray(node)
    if not node or not node:isVisible() then
        return
    end

    -- 1. 检查当前节点是否是精灵 (cc.Sprite)
    if   tolua.type(node) == "cc.Sprite"  then
        -- 获取或创建灰度着色器状态
         CCCommonUtilsForLua:setSpriteGray(node,true)
    end

    -- 2. 递归处理所有子节点
    local children = node:getChildren()
    for _, child in ipairs(children) do
        self:setAllSpritesToGray(child)
    end
end

function PreferredGiftPackCell:onButtonBuy()
   
    if  self.isBuy then 
        return 
    end 
   LiBaoController.getInstance():callPayment(self.params.id, self.index)
end 
function PreferredGiftPackCell:setButtonString()
     self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_newPriceLabel ,hideNodeName = "m_newPriceLabel",parent = self.ui})

     local newPrice = LuaController:call("getDollarString",  self.params.dollar,  self.params.product_id)
     self.ui.m_newPriceLabel:setString(newPrice)

      if self.payButton then 
            local  bullionPrice = math.ceil(tonumber( self.params.dollar or 0))
            self.payButton:setString(bullionPrice)
      end 

      if self.isBuy then 
        self.ui.m_newPriceLabel:setString(getLang("169108"))
        if self.payButton then 
            self.payButton:setString(getLang("169108"),false)
           -- m_pControlBuy
        end 
      end 

end 
function PreferredGiftPackCell:setExItems(exItems)

   if not table.isNilOrEmpty(exItems) then
    local v = exItems[1]
     local itemData = {
            type = "7",
            value = {
                id = v.itemId,
                num = v.num,
            },
        }
    local goodsIcon = utils.makeGoodsIcon(itemData,0,nil,{"blankFrame.png",
            70,1,{cc.c3b(255, 230, 159),26} })
        self.ui.m_pNodeItem:addChild(goodsIcon)
        goodsIcon.m_nameTxt:setVisible(false)
        local icon_bg = goodsIcon.m_sprNode:getChildByTag(GOODS_BG_TAG)
        goodsIcon:setScale(0.8)
        icon_bg:setSpriteFrame(CCLoadSprite:call("getSF", "blankFrame.png"))
       self.ui.m_pLabelTTF18:setString(v.num)
   else 
    self.ui.m_pNodeOther:setVisible(false)
   end
  --   self:setAllSpritesToGray(goodsIcon)
end 


function PreferredGiftPackCell:initTableView()
    if not self.m_tableView then

	    --	local size = self.ui.m_pNodeList:getContentSize()

        self.m_tableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(
            function(tab, idx)
                return self:cellSizeForTable(tab, idx)
            end,
            cc.TABLECELL_SIZE_FOR_INDEX
        )
        self.m_tableView:registerScriptHandler(
            function(tab, idx)
                return self:tableCellAtIndex(tab, idx)
            end,
            cc.TABLECELL_SIZE_AT_INDEX
        )
        self.m_tableView:registerScriptHandler(
            function(tab)
                return self:numberOfCellsInTableView(tab)
            end,
            cc.NUMBER_OF_CELLS_IN_TABLEVIEW
        )
        self.ui.m_pNodeList:addChild(self.m_tableView)
    end
    self.m_tableView:reloadData()
      
     
    
    if self.isAction and not self.isBuy then 

        local unitHeight = 102
        local min = self.m_tableView:minContainerOffset()
        self.m_tableView:setContentOffset(ccp(0, min.y -  self.ui.m_pNodeList:getContentSize().height))
        self.m_tableView:setContentOffsetInDuration(ccp(0, min.y), 0.3)  
        
        if not self.sp_effect then 
            local name = "sk_PreferredGiftPack_cell"..self.index..".json"
            local atlas = "sk_PreferredGiftPack_cell"..self.index..".atlas"
            self.sp_effect = self:initSpine(name,atlas,"animation",self.ui.m_pNodeSpine,false)
        else 
            self.sp_effect:setAnimation(0,"animation",false)--初始状态都是待机
        end 
    
    end 
    
end

function PreferredGiftPackCell:cellSizeForTable(tab, idx)
  return 102, 102
end 

function PreferredGiftPackCell:tableCellAtIndex(tab, idx)
   if idx >= #self.m_itemListTbl then
        return
    end

    local luaIndex = idx + 1

    local itemData = self.m_itemListTbl[luaIndex]

    local cell = tab:dequeueCell()

    if not cell then
        cell = PreferredGiftItemCell:create() --默认为0
    end

    cell:refreshCell(itemData,luaIndex,self.isBuy)

    return cell
end 

function PreferredGiftPackCell:numberOfCellsInTableView(tab)
  return #self.m_itemListTbl
end 

function PreferredGiftPackCell:initSpine(jsonName,atlasName,action,pNode,loop)
    
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath ..jsonName
    local atlas = dpath .. atlasName
    local isLoop = (loop == nil ) and  true  or loop 
    if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
            animationObj:setAnimation(0,action , isLoop)--初始状态都是待机
            if pNode then 
                pNode:addChild(animationObj) 
            end 
             
          return    animationObj  
        end
    end

    return nil 
end 
----------------------------PreferredGiftItemCell----------------------------------------
function PreferredGiftItemCell:create()
    local view = PreferredGiftItemCell:new()
    utils.getExtendClass("Template_ui"):create(view, "PreferredGiftItemCell.ccbi", 0, nil, true,nil)
    if view:initView() then
        return view
    end

    return nil
end

function PreferredGiftItemCell:initView()
  self.iconWidth = 100
  return true
end 
function PreferredGiftItemCell:refreshCell(params,index,isBuy)
   self.params = params
   LibaoCommonFunc.createDataItemTouchNode({
        itemData = self.params,
        iconNode = self.ui.m_pNodeItem,
        iconSize = self.iconWidth,
        nameLabel = self.ui.m_numLabel,
        numLabel = self.ui.m_numLabel,
     --   touchParentNode = self.ui.parentNode,
        beTouch = true,
        })
   self.ui.m_pNodeRoot:setPosition(ccp(56,51))
--    if isBuy then 
--      self:setAllSpritesToGray(self.ui.m_pNodeRoot)
--    end 
  
end

function PreferredGiftItemCell:setAllSpritesToGray(node)
    if not node or not node:isVisible() then
        return
    end

    -- 1. 检查当前节点是否是精灵 (cc.Sprite)
    if   tolua.type(node) == "cc.Sprite"  then
        -- 获取或创建灰度着色器状态
         CCCommonUtilsForLua:setSpriteGray(node,true)
    end

    -- 2. 递归处理所有子节点
    local children = node:getChildren()
    for _, child in ipairs(children) do
        self:setAllSpritesToGray(child)
    end
end

return PreferredGiftPackCell
