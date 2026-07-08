
----------------
--宝藏友方 界面
----------------
local DHBossFriendlyNode = class("DHBossFriendlyNode", PopupBaseView)
local DHBossController =  require("game.activity.DunHuangBoss.DHBossController")
local default_ccb_ui = "game.activity.DunHuangBoss.DHBossFriendlyNode_ui"

local Utils = Drequire('game.formationTrain.utils.Utils')

function DHBossFriendlyNode:create(viewSize)

	local node = DHBossFriendlyNode.new(viewSize)
	if node:initNode() then return node end
end

function DHBossFriendlyNode:ctor(viewSize)
   
    Drequire(default_ccb_ui):create(self,5,viewSize)
	self.actId = actId
	self.controller = DHBossController.getInstance()
	self.selectId = 1
	self:initBase()
end


function DHBossFriendlyNode:disTimer()  --计时器
    

    if not  self.controller.bossdata.endChooseTime then
        -- body
        self.festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    
        local startTime, endTime = self.festivalCtl:getActivityStartAndEndTime(self.controller.activityId)
        local disTime = endTime -  getWorldTime()
    
        return disTime < 24*60*60  --小于24小时
    else
        
        local  endTime =  tonumber(self.controller.bossdata.endChooseTime)/1000
        return endTime < getWorldTime()  --小于24小时
    end

    return true
        -- body
end


function DHBossFriendlyNode:create(actId, ccb_ui)
	local node = DHBossFriendlyNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function DHBossFriendlyNode:initNode( )
	return true
end

function DHBossFriendlyNode:initBase()
    
     
    self.dataConfig = self.controller:compareCamp(DHBossController.CampType.CampA) and DHBossController.DHBossCamp1 or DHBossController.DHBossCamp2
	self:setBossBaseInfo()

    self:updateItems()
    tolua.cast(self.ui.m_clipBlood1, "cc.ClippingRectangleNode")

	--self:refreshUI()
    self:updateBloodData()
    self:updateHelpTable()
    self:initBossSpine()
    self:updateBoxText()
    self:updateViewIcon()

    if self:disTimer() then 
        self.ui.m_btnCamp:setEnabled(false)
    else 
        self.ui.m_btnCamp:setEnabled(true)
    end 
     
     
     self.ui.m_pScrollView20:setContentSize(cc.size(200,75))
     --self.ui.m_pScrollView20:setBounceable(true)
   
end

function DHBossFriendlyNode:updateItems()  --更新数量和排序
    -- body
    self.viewItems  = {}
    
    for k,v in pairs(self.controller.donateItem) do
        -- body
        local toolInfo = ToolController:call("getToolInfoForLua", tonumber(v.itemId))
        if toolInfo then
            local count = toolInfo:call("getCNT")
          --  if count > 0  then
                -- body]
                v.color = 0
                v.count = count
                local color  = CCCommonUtilsForLua:call("getPropById",tostring(v.itemId), "color")
                v.color = tonumber(color)
                self.viewItems[#self.viewItems+1] = v
           -- end
        end 
        --ocal itemData = self.controller.donateItem[luaIdx]
    end
    
    table.sort(self.viewItems,function (a,b)
        -- body
        local isChange = 0
        local isChange1 = 0
        
        isChange = (a.count > 0) and 1000 or 0
        isChange1 = (b.count > 0) and  1000 or 0
            -- body
        if isChange >  isChange1   then
            -- body
            return true
        else 
            return false 
        end
    
        if a.color > b.color then
            -- body
            return true
        elseif a.color < b.color then
            
            return false
        else
            -- body
            return tonumber(a.itemId) > tonumber(b.itemId)
        end
       
            -- body
        

        return false
    end)
    --这里需要排序 

end

function DHBossFriendlyNode:updateBoxText()
    -- body

	    local leftNum =  (tonumber(self.controller.bossdata.donationNum) and   tonumber(self.controller.bossdata.donationNum)  > 0) and tonumber(self.controller.bossdata.donationNum) or 0
        local textFomat1 = "<s 20><c 742d04ff>"
        local textFomat2 = "<c 4c721fff>"
        --今日还可获得{0}次奖励
        local text = textFomat1..getLang("52571026",textFomat2..leftNum..textFomat1)
        local tempLb = cc.Label:createWithSystemFont(getLang("52571026",leftNum), "Helvetica", 20)
        local width = tempLb:getContentSize().width
        width = width > 200 and 200 or width +10
        local contentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
        self.ui.m_nodeBoxDesc:removeAllChildren()
        self.ui.m_nodeBoxDesc:addChild(contentLabel)
        self.ui.m_nodeBoxDesc:setPositionX(-width/2 -60)

end

function DHBossFriendlyNode:initBossSpine()

	local  dataString = self.controller:getDataBase(self.dataConfig,"k1")
	local  spineNameArray = string.split(dataString,"|")
    local  bossASpine = nil 
    local  fileName = spineNameArray[1]
    local  jsonName = spineNameArray[2] 
    
    if fileName and  jsonName then
        -- body
        bossASpine =  self.controller:createAnimation(fileName,jsonName)
    end
    
    if bossASpine then
        -- body
        bossASpine:setAnimation(0, "dj", true)
        self.ui.m_pNodeSpine:addChild(bossASpine)
    end

end 

function DHBossFriendlyNode:viewReward(tbl)   --刷新ui 


    local posx = self.ui.m_pNodeActionStar:getPositionX()
    local posy = self.ui.m_pNodeActionStar:getPositionY()
    self:showAnimation(cc.p(posx,posy))
end 

function DHBossFriendlyNode:updateBloodData(tbl)
     

    Dprint(tbl,"DHBossFriendlyNode")
    local curhp = 0
    local maxhp = 0
   if self.controller:compareCamp(DHBossController.CampType.CampA)  then
       curhp = tonumber(self.controller.bossdata.aCurHP) 
       maxhp = tonumber(self.controller.bossdata.aMaxHP) 
   elseif  self.controller:compareCamp(DHBossController.CampType.CampB)  then
       curhp = tonumber(self.controller.bossdata.bCurHP) 
       maxhp = tonumber(self.controller.bossdata.bMaxHP) 
   end

    self:refreshBloodBar(curhp,maxhp)

end 
function DHBossFriendlyNode:showAnimation(pos)
    -- 动画
    local node = Utils.createParticle('petupgrade_lizituowei1')
    node:setPosition(pos)
    self.ui.m_pLayerMain:addChild(node)
    local beziercofig = {}
    -- end
    local endx = self.ui.m_pNodeActionEnd:getPositionX()
    local endy = self.ui.m_pNodeActionEnd:getPositionY()
	beziercofig[3] = cc.p(endx,endy)
    --cc.p(endx,endy)
    -- control
    beziercofig[1] = cc.p(pos.x+300, pos.y/2)
    beziercofig[2] = beziercofig[1]
    local forward = cc.BezierTo:create(1, beziercofig)
    forward = tolua.cast(forward, "cc.ActionInterval")
    node:runAction(cc.Sequence:create(cc.DelayTime:create(0.8),forward, cc.CallFunc:create(function ()
       self.ui.m_pNodeActionEnd:removeAllChildren()
       local particle = Utils.createParticle('petupgrade_lizituowei2')
       self.ui.m_pNodeActionEnd:addChild(particle)
    end), cc.RemoveSelf:create()))
end
function DHBossFriendlyNode:refreshUI()   --刷新ui 
     
   
    self:updateBloodData()
    self:updateItems()
    --self:updateHelpTable()
    self:updateBoxText()
    self:updateViewIcon()
    self:setBossBaseInfo()
   
    self.m_tableView:reloadData()
end

function DHBossFriendlyNode:setBossBaseInfo()
	-- body
    self.ui.m_pLabelATKRank:setString(getLang("52571013",self.controller:getRealNum(self.controller.bossdata.killRank))) -- 进攻排名
	self.ui.m_pLabelHelpRank:setString(getLang("52571014",self.controller:getRealNum(self.controller.bossdata.donateRank))) --援助排名
	self.ui.m_pLabelATKIntegral:setString(getLang("52571015",self.controller:getRealNum(self.controller.bossdata.killScore))) --进攻积分
	self.ui.m_pLabelHelpIntegral:setString(getLang("52571016",self.controller:getRealNum(self.controller.bossdata.donateScore))) --援助积分
	-- self.ui.m_pLabelATKRank:setString(getLang("52571013",self.controller.bossdata.killRank)) -- 进攻排名
	-- self.ui.m_pLabelHelpRank:setString(getLang("52571014",self.controller.bossdata.donateRank)) --援助排名
	-- self.ui.m_pLabelATKIntegral:setString(getLang("52571015",self.controller.bossdata.killScore)) --进攻积分
	-- self.ui.m_pLabelHelpIntegral:setString(getLang("52571016",self.controller.bossdata.donateScore)) --援助积分
    local  bossName = self.controller:getDataBase(self.dataConfig,"k2")
    self.ui.m_lb1:setString(getLang(bossName))
end


function DHBossFriendlyNode:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.viewItems then return end
    
    local cell = tab:dequeueGrid()
    local itemData = self.viewItems[luaIdx]
    dump(itemData,"itemData")
    if not cell then 
        cell = Drequire("game.activity.DunHuangBoss.DHBossDonateItemCell"):create(self.ui.m_pNodeList) 
        local function setSelect(index)
            -- body
            if (index) == self.selectId then
                -- body
                return 
            end
            local cell =  self.m_tableView:getGrideAtIndex(self.selectId - 1)
            if cell then
                -- body
                cell:updateSelect(false) 
            end
            self.selectId = index
            self:updateViewIcon()
        end
        cell:setSelectFun(setSelect)
    else 
        cell:updateByData(itemData)
    end

   
    cell:refreshCell(itemData,luaIdx,self.selectId == luaIdx)
	
	return cell
end


-- function DHBossFriendlyNode:inti()
--     -- body
-- end

function DHBossFriendlyNode:updateViewIcon()
    -- body
    local  itemData = self.viewItems[self.selectId]
    
    self.ui.m_iconSpNode:removeAllChildren()
   
    local  m_itemId =  tonumber(itemData.itemId) 
    local toolInfo = ToolController:call("getToolInfoForLua", m_itemId)
		if toolInfo then
			local count = toolInfo:call("getCNT")
			-- self.m_count = count
			-- self.m_numLabel:setString(tostring(count))
			local name = CCCommonUtilsForLua:call("getNameById", tostring(m_itemId))

            local text = name .."("..getLang("52571024", itemData.num) ..")"
			self.ui.itemName:setString(text)
			local desc = CCCommonUtilsForLua:call("getPropById", tostring(m_itemId), "description")
			self.ui.itemDes:setString(getLang(desc))
            self.ui.itemDes:setAnchorPoint(cc.p(0.0,1))
            self.ui.itemDes:setPositionY(70)
            if count > 0 then
                -- body
                self.ui.m_marchBtn:setEnabled(true)
            else 
                self.ui.m_marchBtn:setEnabled(false)
            end
            self.ui.m_pLabelTTF9:setString(getLang("52571024", itemData.num))
            CCCommonUtilsForLua:call("createGoodsIcon", m_itemId , self.ui.m_iconSpNode, CCSize(72, 72))
		end
end

function DHBossFriendlyNode:numberOfCellsInTableView()
    return math.ceil(#self.viewItems / 6)
end

function DHBossFriendlyNode:numberOfGridsInCell()
    return 5
end

function DHBossFriendlyNode:gridSizeForTable()
    return 90, 90
end

function DHBossFriendlyNode:onClickBoxBtn()

    local rewardId = self.controller.bossdata.donationReward
    Dprint("rewardId = ",rewardId)

    local  reward = arrayToLuaTable(GlobalData:call("getCachedRewardData", rewardId))
    if  table.isNilOrEmpty(reward) then
        GlobalData:call("shared"):call("requestRewardData", rewardId)
    end
    local view = Drequire("commonView.RewardListShowView"):create({
        rewardId = rewardId, 
        reward= reward,
    })
    PopupViewController:call("addPopupView", view)
end 

function DHBossFriendlyNode:onPopupReturnClick()

    PopupViewController:call("removePopupView", self)
end

function DHBossFriendlyNode:updateHelpTable()
	-- body

	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end


	local size = self.ui.m_pNodeList:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:reloadData()
    self.ui.m_pNodeList:addChild(self.m_tableView)
end

function DHBossFriendlyNode:refreshBloodBar(curBlood,maxBlood)
    
    curBlood = curBlood and curBlood or 0
    maxBlood = maxBlood and maxBlood or 0

    local rect = self.ui.m_clipBlood1:getClippingRegion()
    rect.width = 460 * (curBlood/maxBlood)
    self.ui.m_clipBlood1:setClippingRegion(rect)  
    local perStr = string.format("%.2f", curBlood/maxBlood*100)
    self.ui.m_lbBlood:setString(perStr.."%")
    self.ui.m_clipBlood1:setVisible(true)
end


function DHBossFriendlyNode:onEnter()
    registerScriptObserver(self, self.refreshUI, "MSG_DHBOSS_ACTIVITIES_DATA")
    registerScriptObserver(self, self.viewReward, "MSG_DHBOSS_ACTIVITIES_Reward")
end

function DHBossFriendlyNode:onExit()
	unregisterScriptObserver(self,"MSG_DHBOSS_ACTIVITIES_Reward")
    unregisterScriptObserver(self,"MSG_DHBOSS_ACTIVITIES_DATA")

end



function DHBossFriendlyNode:onClickAssistance()
    
    if self.controller:isTimeOver() then
        -- body
        self.ui.m_marchBtn:setEnabled(false)
        return 
    end 
    
    local  itemData = self.viewItems[self.selectId]

    local  m_itemId =  tonumber(itemData.itemId) 
    local toolInfo = ToolController:call("getToolInfoForLua", m_itemId)
    local count  =  0
    if toolInfo then
         count = toolInfo:call("getCNT")
         Dprint("count = ",count)
    end

    local  data = {}
    data.itemId = tonumber(itemData.itemId) 
    data.minNum = 1
    data.maxNum = count
    data.content = "52571057"
    data.contentNum =  tonumber(itemData.num)
    data.content1 = "52571054;".."1"
    data.btn1Name = getLang("52571055").."x"..data.maxNum
    data.btn2Name = getLang("52571025")
    data.sureContent = "52571056"
    data.okCallBack = function (num)
        local itemStr =  m_itemId..";"..num
        self.controller:sendDHBossDonation(itemStr)
        local curView = PopupViewController:call("getCurrentPopupView")  
         PopupViewController:call("removePopupView", curView)
        
    end
   

    data.onClickBtnMax = function (num)
        local itemStr =  m_itemId..";"..num
        self.controller:sendDHBossDonation(itemStr)
        local curView = PopupViewController:call("getCurrentPopupView")  
         PopupViewController:call("removePopupView", curView)
        
    end

    -- data.cancelCallBack = function ( )		
    --     local curView = PopupViewController:call("getCurrentPopupView")  
    --     PopupViewController:call("removePopupView", curView)  
    -- end

    local view = Drequire("game.EastRoad.DonateItemSelectUI"):create(data)
    PopupViewController:addPopupView(view)    

   
end 
function DHBossFriendlyNode:onClickHelp()
    local des  = self.controller:getDataBase(self.dataConfig ,"k8")
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(des))
	PopupViewController:addPopupView(view)
end


function DHBossFriendlyNode:onClickCamp()
        
    if self:disTimer() then 
        self.ui.m_btnCamp:setEnabled(false)
        return 
    end 

         local view = Drequire("game.activity.DunHuangBoss.DHBossSelectConfirmNode"):create()
         view:setCkilckFun(function ()
            local changeCamp = -1
            if self.controller:compareCamp(DHBossController.CampType.CampA)  then
                 changeCamp =  DHBossController.CampType.CampB
            elseif self.controller:compareCamp(DHBossController.CampType.CampB) then
                 changeCamp =  DHBossController.CampType.CampA
            end
     
            self.controller:sendDHBossChose(changeCamp,function ()
              self.controller:sendDHBossData(true)
               PopupViewController:call("removePopupView", self)
            
           end)
            
            
         end,nil)
         PopupViewController:addPopupView(view) 
     
    
end


function DHBossFriendlyNode:onClickToEnemy()

    local camp =  self.controller:compareCamp(DHBossController.CampType.CampA) and DHBossController.CampType.CampB or DHBossController.CampType.CampA
    self.controller:jumpWorldBossTypeFormCamp(nil,camp)
	local view = self.controller:getCampView(DHBossController.CampViewType.EnemyNode)
	PopupViewController:addPopupInView(view) 
	PopupViewController:call("removePopupView", self)
    
end

function DHBossFriendlyNode:onControlRank()
	loadCommonResource(3, true)
    local view = self.controller:getCampView(DHBossController.CampViewType.RankNode)
    PopupViewController:addPopupInView(view)
end



function DHBossFriendlyNode:onClickDetailBtn()
	
	
end

return DHBossFriendlyNode
