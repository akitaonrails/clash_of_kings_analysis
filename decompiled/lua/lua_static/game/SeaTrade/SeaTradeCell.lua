
--码头航海贸易 cell
local SeaTradeCell = class('SeaTradeCell', cc.TableViewCell)
local SeaTradeCtl = require('game.SeaTrade.SeaTradeCtl'):getInstance()
local SHIPSTATE = SeaTradeCtl.SHIPSTATE
function SeaTradeCell:create()
    local cell = SeaTradeCell.new()
    Drequire("game.SeaTrade.SeaTradeCell_ui"):create(cell, 0)
    return cell
end
function SeaTradeCell:refreshCell(info, idx)
    self.index = idx + 1
    local state = tonumber(info.state)
    
    self.info = info
    self.ui.m_nodeUnlock:setVisible( state ~= SHIPSTATE.LOCK)
    self.ui.m_nodeLock:setVisible(state == SHIPSTATE.LOCK)
    self.shipConfig = SeaTradeCtl:getShipConfig(info.configId)
    self.shipType = self.shipConfig.shipType or "1"
    if state == SHIPSTATE.LOCK then
        --主堡达到{0}等级后解锁
        local level =  self.shipConfig.level
        local textFomat1 = "<s 18><c 787878ff>"
        local textFomat2 = "<c ff0000ff> Lv."
        local tempLb = cc.Label:createWithSystemFont(textFomat1..getLang("52247732"," Lv."..level.." "), "Helvetica", 18)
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
        local count =  self.shipConfig.itemNum[info.itemId]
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
    local bgName = "matouhanghaimaoyi_shipbg_"..self.shipType..".png"
    local tradeBgName = "matouhanghaimaoyi_shipbg_"..self.shipType.."_2"..".png"
    self.ui.m_sprbg:setSpriteFrame(CCLoadSprite:call("loadResource", bgName))
    self.ui.m_sprbgTrade:setSpriteFrame(CCLoadSprite:call("loadResource", tradeBgName))
    local timeBgName = "matouhanghaimaoyi_timebg_"..self.shipType..".png"
    self.ui.m_sprTimeBg:setSpriteFrame(CCLoadSprite:call("loadResource", timeBgName))
    self.ui.m_sprbg:setVisible(state ~= SHIPSTATE.TRADE)
    self.ui.m_sprbgTrade:setVisible(state == SHIPSTATE.TRADE)
    self.ui.m_sprTimeBg:setVisible(false)
    self.ui.m_sprAdd:setVisible(state == SHIPSTATE.FREE and string.isNilOrEmpty(info.itemId))
    self.ui.m_btnAdd:setEnabled(state == SHIPSTATE.FREE)
    local canSpeedUp = state == SHIPSTATE.TRADE and self.shipConfig.canSpeed
    self.ui.m_btnUp:setVisible(canSpeedUp)
    self.ui.m_noSpeedNode:setVisible(not self.shipConfig.canSpeed)
    self.ui.m_btnRecall:setVisible(state == SHIPSTATE.TRADE)
    local recallPosY = canSpeedUp and 2 or 26
    self.ui.m_btnRecall:setPositionY(recallPosY)
    self.ui.m_btn:setVisible(state == SHIPSTATE.FREE or state == SHIPSTATE.REWARD)
    self.ui.m_btn:setEnabled(true)
    self.ui.m_lbDesc:setString("")
    self.ui.m_lbTime:setString("")
    self.ui.m_sprShip:setSpriteFrame(CCLoadSprite:call("loadResource", "matouhanghaimaoyi_ship_"..self.shipType..".png"))
    self.ui.m_sprShip:setVisible(true)
    self.ui.m_sprLang:setVisible(false)
  
    if state == SHIPSTATE.FREE then
        --52226939=点击选择贸易物品
        --52247737=贸易时间
        local desc = string.isNilOrEmpty(info.itemId) and "52226939" or "52247737"
        self.ui.m_lbDesc:setString(getLang(desc))
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52226942")) 
        local costTime = self.shipConfig.itemCostTime[info.itemId]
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
function SeaTradeCell:setAni(state)
   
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

function SeaTradeCell:onClickAdd()
    -- 选择奖励
    local view = Drequire('game.SeaTrade.SeaTradeReward'):create(self.info,self.index)
    PopupViewController:addPopupView(view)
end
-- 派遣|领奖
function SeaTradeCell:onClickBtn()
    self.ui.m_btn:setEnabled(true)
    if self.state == SHIPSTATE.FREE then
        if string.isNilOrEmpty(self.info.itemId) then
            self:onClickAdd()
            return
        end
        SeaTradeCtl:reqSendShip(self.info.uuid,self.index)
    elseif self.state == SHIPSTATE.REWARD then
        SeaTradeCtl:reqShipReward(self.info.uuid,self.index)
    end
end
-- 加速
function SeaTradeCell:onClickSpeed()
    local data = SeaTradeCtl:getData()
    -- 检查加速相关
    local speedTimes = tonumber(data.speedTimes)
    local speedLimit = tonumber(data.speedLimit)
    if speedTimes >= speedLimit then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("52227013")) -- 52227013=今日已经到达加速最大次数
        return
    end
    local gold = SeaTradeCtl:getSpeedUpGold(speedTimes + 1)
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
		SeaTradeCtl:reqSpeedUp(self.info.uuid,self.index)
	end  
    YesNoDialogExp(getLang('52226956'), getLang("52226957", gold, getLang('9461027')), oKCallBack)
end
-- 召回
function SeaTradeCell:onClickRecall()
    --52226953=警告
    --52226954=召回船只将无法获得任何奖励。
    local function oKCallBack()
		SeaTradeCtl:reqRecallShip(self.info.uuid,self.index)
	end  
    YesNoDialogExp(getLang('52226953'), getLang("52226954"), oKCallBack)
end
function SeaTradeCell:onEnter()
end

function SeaTradeCell:onExit()
end

return SeaTradeCell