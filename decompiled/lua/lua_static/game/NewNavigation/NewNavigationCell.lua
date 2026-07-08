
--码头航海贸易 cell
local NewNavigationCell = class('NewNavigationCell', cc.TableViewCell)
local NewNavigationCtl = require('game.NewNavigation.NewNavigationCtl'):getInstance()
local SHIPSTATE = NewNavigationCtl.SHIPSTATE

local LuaAdController = require("game.controller.LuaAdController").getInstance()

function NewNavigationCell:create()
    local cell = NewNavigationCell.new()
    Drequire("game.NewNavigation.NewNavigationCell_ui"):create(cell, 0)
    return cell
end


function NewNavigationCell:setPortActItem()
    local rewardInfo = PortActController:call("getInstance"):getProperty("m_rewardInfo")
    if string.isNilOrEmpty(rewardInfo) then
        return false
    end

    local rewardList = string.splitNSep(rewardInfo, "|")
    if table.isNilOrEmpty(rewardList) then
        return false
    end

    local rewardData = string.splitNSep(rewardList[1], ",")
    if #rewardData < 3 then
        return false
    end
    if rewardData[1] ~= "goods" then
        return false
    end

    local toolId = rewardData[2]
    local tInfo = ToolController:call("getToolInfoByIdForLua", atoi(toolId))
    if tInfo == nil then
        return false
    end

    self.ui.m_nodeIcon:removeAllChildren()

    local count =  rewardData[3]
    local goods_icon = utils.makeGoodsIcon(toolId,count,RewardTypeConfig.R_GOODS,{"blankFrame.png",
    80,1,{cc.c3b(255, 255, 255),18} })
    self.ui.m_nodeIcon:addChild(goods_icon)
    local lbbg = CCLoadSprite:createSprite("W_tongyongjianbian01.png")
    goods_icon:addChild(lbbg,1)
    lbbg:setAnchorPoint(1,0)
    lbbg:setPosition(ccp(40,-40))
    lbbg:setColor(ccc3(0,0,0))
    lbbg:setFlipX(true)
    lbbg:setScale(1.2,1)

end 
function NewNavigationCell:refreshTimeRewardCell(info, idx)
    self.index = idx + 1
    self.info = info
    -- self.rewardMap = NewNavigationCtl:getRewardMapByType(self.info.type)
    self.shipConfig = NewNavigationCtl:getShipConfig(info.configId)
    self.ui.m_nodeUnlock:setVisible( state ~= SHIPSTATE.LOCK)
    self.ui.m_nodeLock:setVisible(state == SHIPSTATE.LOCK)

    local bgName = self.shipConfig.bgDock..".png"
    local tradeBgName = self.shipConfig.bgVoyage..".png"
    self.ui.m_sprbg:setSpriteFrame(CCLoadSprite:call("loadResource", bgName))
    self.ui.m_sprbgTrade:setSpriteFrame(CCLoadSprite:call("loadResource", tradeBgName))
    
    self.ui.m_sprShip:setSpriteFrame(CCLoadSprite:call("loadResource", self.shipConfig.pic..".png"))
    self.ui.m_sprShip:setVisible(true)

    self.ui.m_btnUp:setVisible(true)
    self.ui.m_btnRecall:setVisible(true)
    self.ui.m_btn:setVisible(false)
    self.ui.m_sprTimeBg:setVisible(false)
    self.ui.m_lbTime:setVisible(false)
    self.ui.m_sprAdd:setVisible(false)
    self.ui.m_noSpeedNode:setVisible(false)
    self.ui.m_labelAdRate:setVisible(true)
    self.ui.m_sprbg:setVisible(true)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("105036")) 
     
    self:setPortActItem()
    self:refreshPortActButton()
    self:refreshAdvInfo()
    self.ui.m_pNodeAdv:setVisible(true)
end 

function NewNavigationCell:refreshAdvInfo()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRecall, getLang("167549")) 
    local now = getTimeStamp()
     self.ui.m_pNodeAdv:setVisible(true)
    local _adData, _ = LuaAdController:getDataByTypes(AD_TYPE.CARGO_BOX)
    if _adData and _adData.open > 0 and _adData.cur < _adData.max then
        if _adData.flag or LuaAdController:isCanPlay(AD_TYPE.CARGO_BOX) then
            _adData.flag = true
            local _offset = LuaAdController:getNextAdStamp() - now
            if _offset > 0 then
                self.ui.m_pLabelAdvTimes:setString(format_time(_offset))
                self.ui.m_btnRecall:setEnabled(false)
            else
                self.ui.m_pLabelAdvTimes:setString(getLang("682815", _adData.max - _adData.cur, _adData.max))   --682815=今日：{0}/{1}
                local isEnabled = self.ui.m_btnUp:isEnabled()
                self.ui.m_btnRecall:setEnabled(isEnabled)
            end
            
         
            local _curMulti, _, _ = LuaAdController:getMultiData(_adData.cur, _adData.multiTimesAndNums)
            if _curMulti then
            self.ui.m_labelAdRate:setString(string.format("x%s", _curMulti))
            end 
        end
    elseif _adData and _adData.open > 0 and _adData.cur >= _adData.max then
        self.ui.m_labelAdRate:setString("")
        self.ui.m_pLabelAdvTimes:setString(getLang("682815", 0, _adData.max))
        self.ui.m_btnRecall:setEnabled(false)
    else 
         self.ui.m_btnRecall:setEnabled(false)
         self.ui.m_labelAdRate:setString("")
         self.ui.m_pNodeAdv:setVisible(false)
    end

end 
function NewNavigationCell:refreshPortActButton()
     
    local targetTime = PortActController:call("getInstance"):getProperty("m_nextRewardTime")
    local now = getTimeStamp()
    if targetTime > now then
         self.ui.m_btnUp:setEnabled(false)
        --  CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnUp, getLang("105036"))
          CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnUp, CC_SECTOA(targetTime - now))
        --  utils.attachCDForLabel( self.ui.m_lbTime, targetTime/1000,{{func=function (  )
        --      self:refreshPortActButton()
		-- end}})
    else 
        self.ui.m_btnUp:setEnabled(true)
        CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnUp, getLang("105036"))
    end 

end 
function NewNavigationCell:refreshBoatCell(info, idx)
       self.index = idx + 1
    local state = tonumber(info.state)
    
   
    self.info = info
    self.rewardMap = NewNavigationCtl:getRewardMapByType(self.info.type)
    self.ui.m_nodeUnlock:setVisible( state ~= SHIPSTATE.LOCK)
    self.ui.m_nodeLock:setVisible(state == SHIPSTATE.LOCK)
    self.shipConfig = NewNavigationCtl:getShipConfig(info.configId)
    self.shipType = self.shipConfig.type or "1"
    self.ui.m_pNodeAdv:setVisible(false)
    self.ui.m_labelAdRate:setVisible(false)
    self.ui.m_pLabelTTF32:setString(getLang("52792198"))
    if state == SHIPSTATE.LOCK then
        --主堡达到{0}等级后解锁
        local level =  self.shipConfig.unlockLevel
        local textFomat1 = "<s 18><c 787878ff>"
        local textFomat2 = "<c ff0000ff> Lv."

        local  unlockStr =  self.shipType ~= "2" and   "52247732" or "52226946"
        local tempLb = cc.Label:createWithSystemFont(textFomat1..getLang(unlockStr," Lv."..level.." "), "Helvetica", 18)
        local width = math.min(tempLb:getContentSize().width,300)
        local text = textFomat1..getLang("52247732",textFomat2..level.." "..textFomat1)
        local contentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
        self.ui.m_lbLock:removeAllChildren()
        self.ui.m_lbLock:addChild(contentLabel)
        return
    end
    --道具
    self.ui.m_nodeIcon:removeAllChildren()
    if not string.isNilOrEmpty(info.itemId) then
        local count =  self.rewardMap[info.itemId].itemCount
        local goods_icon = utils.makeGoodsIcon(info.itemId,count,RewardTypeConfig.R_GOODS,{"blankFrame.png",
        80,1,{cc.c3b(255, 255, 255),18} })
        self.ui.m_nodeIcon:addChild(goods_icon)
        local lbbg = CCLoadSprite:createSprite("W_tongyongjianbian01.png")
        goods_icon:addChild(lbbg,1)
        lbbg:setAnchorPoint(1,0)
        lbbg:setPosition(ccp(40,-40))
        lbbg:setColor(ccc3(0,0,0))
        lbbg:setFlipX(true)
        lbbg:setScale(1.2,1)
       
    end
    local bgName = self.shipConfig.bgDock..".png"
    local tradeBgName = self.shipConfig.bgVoyage..".png"
    self.ui.m_sprbg:setSpriteFrame(CCLoadSprite:call("loadResource", bgName))
    self.ui.m_sprbgTrade:setSpriteFrame(CCLoadSprite:call("loadResource", tradeBgName))
    -- local timeBgName = "matouhanghaimaoyi_timebg_"..self.shipType..".png"
    -- self.ui.m_sprTimeBg:setSpriteFrame(CCLoadSprite:call("loadResource", timeBgName))
    self.ui.m_sprbg:setVisible(state ~= SHIPSTATE.TRADE)
    self.ui.m_sprbgTrade:setVisible(state == SHIPSTATE.TRADE)
    self.ui.m_sprTimeBg:setVisible(false)
    self.ui.m_sprAdd:setVisible(state == SHIPSTATE.FREE and string.isNilOrEmpty(info.itemId))
    self.ui.m_btnAdd:setEnabled(state == SHIPSTATE.FREE)
    local canSpeedUp = state == SHIPSTATE.TRADE and  self.shipConfig.onSpeed == "1"
    self.ui.m_btnUp:setVisible(canSpeedUp)
    if self.shipConfig.onSpeed == "1" then 
        self.ui.m_pLabelTTF32:setString(info.speedTimes.."/"..info.speedLimit)
    end 
   -- self.ui.m_noSpeedNode:setVisible(self.shipConfig.onSpeed ~= "1")
    self.ui.m_btnRecall:setVisible(state == SHIPSTATE.TRADE)
    local recallPosY = canSpeedUp and 2 or 26
    self.ui.m_btnRecall:setPositionY(recallPosY)
    self.ui.m_btn:setVisible(state == SHIPSTATE.FREE or state == SHIPSTATE.REWARD)
    self.ui.m_btn:setEnabled(true)
    self.ui.m_lbDesc:setString("")
    self.ui.m_lbTime:setString("")
    self.ui.m_sprShip:setSpriteFrame(CCLoadSprite:call("loadResource", self.shipConfig.pic..".png"))
    self.ui.m_sprShip:setVisible(true)
    self.ui.m_sprLang:setVisible(false)
  
    if state == SHIPSTATE.FREE then
        --52226939=点击选择贸易物品
        --52247737=贸易时间
        local desc = string.isNilOrEmpty(info.itemId) and "52226939" or "52247737"
        self.ui.m_lbDesc:setString(getLang(desc))
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52226942")) 
        local costTime = self.rewardMap[info.itemId] and self.rewardMap[info.itemId].itemCostTime or nil
        if costTime then
            self.ui.m_lbTime:setString( format_time(costTime))
            self.ui.m_sprTimeBg:setVisible(true)
        end
    elseif  state == SHIPSTATE.TRADE then
        self.ui.m_sprTimeBg:setVisible(true)
        --52247738
        self.ui.m_lbDesc:setString(getLang("52247738"))
        utils.attachCDForLabel( self.ui.m_lbTime, tonumber(info.endTime)/1000,{{func=function (  )
             info.state = SHIPSTATE.REWARD
             self:refreshCell(info,idx)
		end}})
    elseif state == SHIPSTATE.REWARD then
        --52247739=已返回
        self.ui.m_lbDesc:setString(getLang("52247739"))
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52226945")) 
    end
    self:setAni(state)
    self.state = state
end 

function NewNavigationCell:refreshCell(info, idx)
     if info.type ~= "0" then
        self:refreshBoatCell(info,idx)
    else
        self:refreshTimeRewardCell(info,idx)
    end
end
function NewNavigationCell:setAni(state)
   
    --self.ui.m_nodeAni:setVisible( state == SHIPSTATE.TRADE)
    self.ui.m_nodeAni1:setVisible(state == SHIPSTATE.TRADE)
    if  state == SHIPSTATE.TRADE then
        --添加动画
        self.ui.m_sprbg:setOpacity(0)
        -- if not self.aniBoatBg then
        --     self.aniBoatBg = utils.createSpine( 'SeaTradeBoatBg' )
        --     if  self.aniBoatBg then
        --         self.ui.m_nodeAni:addChild( self.aniBoatBg)
        --     end
        -- end
        -- if self.aniBoatBg then
        --     self.aniBoatBg:setAnimation(0, "animation", true)
        -- end
        
        if state ~= self.state and self.state ~= nil then
           
            if not  self.aniBoat then                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                
                self.aniBoat = utils.createSpine( 'SeaTradeBoat' )
                if  self.aniBoat then
                    self.ui.m_nodeAni1:addChild( self.aniBoat)
                end
            end
            if self.aniBoat then
                self.aniBoat:setAnimation(0, "boat_"..self.shipType, false)
            end
            self.ui.m_sprbg:setOpacity(255)
            self.ui.m_sprbg:runAction(cc.FadeOut:create(0.5))
        end
        self.ui.m_sprLang:setVisible(not self.aniBoat)
        self.ui.m_sprShip:setVisible(not self.aniBoat)
    end
    if self.state ~= nil and state ~= self.state and self.state == SHIPSTATE.TRADE then
        --状态变化，上一个状态是贸易中状态
        self.ui.m_sprbg:setOpacity(0)
        self.ui.m_sprbg:runAction(cc.FadeIn:create(1))
    end
end

function NewNavigationCell:onClickAdd()
    -- 选择奖励
     if self.info.type == "0" then
        return
    end
    local view = Drequire('game.NewNavigation.NewNavigationReward'):create(self.info,self.index)
    PopupViewController:addPopupView(view)
end
-- 派遣|领奖
function NewNavigationCell:onClickBtn()
        if self.state == SHIPSTATE.FREE then
            if string.isNilOrEmpty(self.info.itemId) then
                self:onClickAdd()
                return
            end
            NewNavigationCtl:reqSendShip(self.info.uuid,self.index)
        elseif self.state == SHIPSTATE.REWARD then
            NewNavigationCtl:reqShipReward(self.info.uuid,self.index)
        end
end
-- 加速
function NewNavigationCell:onClickSpeed()

    if self.info.type == "0" then
         
          AllianceManager:call("getInstance"):call("showRecAlliance")
          PortActController:call("getInstance"):call("startTimeRwd")
    else   
        --local data = NewNavigationCtl:getData()
        -- 检查加速相关
        local speedTimes = tonumber(self.info.speedTimes)
        local speedLimit = tonumber(self.info.speedLimit)
        if speedTimes >= speedLimit then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang("52227013")) -- 52227013=今日已经到达加速最大次数
            return
        end
        local gold = NewNavigationCtl:getSpeedUpGold(speedTimes + 1)
        -- 判断金币数量
        local sumGold = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")
        if sumGold < gold then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100001"))  --E100001=金币不足
            YesNoDialog:call("gotoPayTips")
            return
        end
        --52226957=需要消耗{0}个{1}进行加速。 9461027=金币
        --52226956=提示
        local function oKCallBack()
            NewNavigationCtl:reqSpeedUp(self.info.uuid,self.index)
        end  
        YesNoDialogExp(getLang('52226956'), getLang("52226957", gold, getLang('9461027')), oKCallBack)
    end 
    
end
-- 召回
function NewNavigationCell:onClickRecall()
    --52226953=警告
    --52226954=召回船只将无法获得任何奖励。
    if self.info.type == "0" then
        gNotifierCenter:trigger("NewNavigation_PlayAdv")
    else 
        local function oKCallBack()
            NewNavigationCtl:reqRecallShip(self.info.uuid,self.index)
        end  
        YesNoDialogExp(getLang('52226953'), getLang("52226954"), oKCallBack)
    end
end  

-- function NewNavigationCell:onButtonAdv()
--      gNotifierCenter:trigger("NewNavigation_PlayAdv")
-- end
function NewNavigationCell:doTask()
    if self.info.type ~= "0" then
        return 
    end  
     self:setPortActItem()
     self:refreshPortActButton()
     self:refreshAdvInfo()
end 

function NewNavigationCell:closeSchedule()
    -- if self.schedule then
    --     self:getScheduler():unscheduleScriptEntry(self.schedule)
    -- end
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function NewNavigationCell:applyAdvReward()
    if self.info.type ~= "0" then
        return 
    end
    
    if not self.ui.m_btnUp:isEnabled() then
        return
    end
    
    AllianceManager:call("getInstance"):call("showRecAlliance")
    PortActController:call("getInstance"):call("startTimeRwd")
    self.ui.m_btnUp:setEnabled(false)
end 
function NewNavigationCell:onEnter()
  
     self.entry = scheduleLuaScriptFunc(self, self.doTask)
   -- registerScriptObserver(self, self.doTask, "msg.new.time.rwd.end")
    registerScriptObserver(self, self.doTask, "LuaAdController:refreshData")
    gNotifierCenter:listen("NewNavigation_onClickReward", self.applyAdvReward, self)
end

function NewNavigationCell:onExit()
     self:closeSchedule()
     unregisterScriptObserver(self, "LuaAdController:refreshData")
       gNotifierCenter:ignore("NewNavigation_onClickReward", self.applyAdvReward, self)
   -- unregisterScriptObserver(self, "msg.new.time.rwd.end")
end

return NewNavigationCell