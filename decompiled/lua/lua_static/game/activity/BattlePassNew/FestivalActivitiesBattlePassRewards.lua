local FestivalActivitiesBattlePassRewards = class("FestivalActivitiesBattlePassRewards", cc.Layer)



function FestivalActivitiesBattlePassRewards:ctor(viewsize,controller)
	
     self.controller = controller
     self.viewtSize = viewsize
     --self:setContentSize(viewtSize)
  

	
end

function FestivalActivitiesBattlePassRewards:create(viewsize,controller)
	local node = FestivalActivitiesBattlePassRewards.new(viewsize,controller)

	if node:initNode() then return node end
end

function FestivalActivitiesBattlePassRewards:initNode( )


    local scrollView = cc.ScrollView:create()
    local viewSize = self.viewtSize

    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self:addChild(scrollView) 
  


	

	--创建高级奖励展示
	local  highArr =   self.controller:getRewardsByType(2)
  local  commonArr =   self.controller:getRewardsByType(1)

	local reward1 = self:createItemsLayout(viewSize.width/2,commonArr,cc.size(60,60),5)


	--普通奖励展示
	
	local reward2 = self:createItemsLayout(viewSize.width/2,highArr,cc.size(60,60),5)

	 --local totalHeight =   title1:getContentSize().height*2 +  reward1:getContentSize().height +reward2:getContentSize().height +80
	 local totalHeight = reward2:getContentSize().height

	 --Dprint("title1-----",title1:getContentSize().width,title1:getContentSize().height)
	  --Dprint("title1-----",reward1:getContentSize().width,reward1:getContentSize().height,totalHeight)
       --dump(highArr,"getRewardsByType------")
    scrollView:addChild(reward1) 
    scrollView:addChild(reward2) 

    scrollView:setContentSize(cc.size(viewSize.width,viewSize.height))

   
    reward1:setPosition(cc.p(0-15,viewSize.height-reward1:getContentSize().height-30))


    reward2:setPosition(cc.p(viewSize.width/2-8,viewSize.height-reward2:getContentSize().height-30))
 
     --scrollView:setContentOffset(cc.p(0, viewSize.height))
	return true
end





--创建平铺布局
function FestivalActivitiesBattlePassRewards:createItemsLayout(width,arr,itemsize,space)
   if #arr <= 0 then
   	  return nil
   end

    local layer = cc.Layer:create()
    layer:setAnchorPoint(cc.p(0,0))
   ---计算平铺后 的layer  的高
    local column = 0
    local row = 1
    local widthX = 0
	for i=1,#arr do
	    widthX = widthX + itemsize.width + space
	    if widthX > width then
          if widthX - space > width then
          	 column = i -1          	 
          else
          	column = i
          end

          row = math.ceil(#arr / column)
          break
	         
	    end
	end  
	--Dprint("row-----",row,column)

   local layerHeight = itemsize.height * row + space*(row - 1)
   layer:setContentSize(cc.size(width,layerHeight))
 --- 计算item 位置
  
  for i=1,#arr do
	  	local itemData = arr[i]
	  

	  	local node = cc.Node:create()
	  	node:setContentSize(itemsize)


	  
	  	local itemNode = cc.Node:create()
	  	node:addChild(itemNode)  
	  	itemNode:setPosition(cc.p(itemsize.width/2,itemsize.height/2)) 	   

	  

	  	LibaoCommonFunc.createItemInfoShow(itemData, itemNode, 50, nil, nil, nil, true)

	  	 local itemNumBg = CCLoadSprite:call("createSprite", "BG_yingxiongdengji.png")
        node:addChild(itemNumBg)
        itemNumBg:setScaleX(-0.7)
        itemNumBg:setScaleY(0.7)
        itemNumBg:setAnchorPoint(0, 0.5)
        itemNumBg:setPosition(cc.p(55,10)) 

	  	local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 12, cc.size(0.0,0))
        node:addChild(itemNumLabel)
        itemNumLabel:setAnchorPoint(1, 0.5)
        itemNumLabel:setPosition(cc.p(55,10))  
        itemNumLabel:setString("X"..CC_CMDITOA(itemData.itemNum)) 

	  	layer:addChild(node)



	  	

	   local curColumn = i % column 
	   if curColumn == 0 then
	   	curColumn = column
	   end 
	   local curRaw = math.ceil(i / column)
	  
	  local x = itemsize.width*(curColumn-1) + itemsize.width/2 + space * (curColumn-1)
	  -- Dprint("createItemInfoShow-----",curColumn,curRaw,x)
	  local y = layerHeight - (itemsize.height/2 + itemsize.height*(curRaw -1) + space*(curRaw -1))
	  node:setPosition(x,y) 	
  
  end  
  return layer    
	
end


function FestivalActivitiesBattlePassRewards:createTitle(type)
	--创建背景
	local  layer = cc.Layer:create()
	layer:setContentSize(cc.size(640, 55))
    layer:setAnchorPoint(cc.p(0,0))

	local img = CCLoadSprite:call("createScale9Sprite", "BG_danse05.png")
	img:setContentSize(cc.size(610, 55))
	 img:setAnchorPoint(cc.p(0.5,0))	
	layer:addChild(img)
	img:setPosition(cc.p(layer:getContentSize().width/2,0))
	
	local pic = "ICON_battlepass_lv_"..type..".png"

	local item = CCLoadSprite:call("createSprite", pic)
	layer:addChild(item)
	item:setPosition(cc.p(49,layer:getContentSize().height/2))
	item:setScale(0.8)

	local desc = type == 1 and "350260" or "350261"
    
    local desLabel = cc.Label:createWithSystemFont(getLang(desc), "Helvetica", 22)
    desLabel:setColor(cc.c3b(181, 166, 115))
    layer:addChild(desLabel)  
    desLabel:setPosition(cc.p(item:getPositionX()+item:getContentSize().width,item:getPositionY()) )

    return layer
  
end




function FestivalActivitiesBattlePassRewards:onEnter()
  
end

function FestivalActivitiesBattlePassRewards:onExit()	

end



return FestivalActivitiesBattlePassRewards