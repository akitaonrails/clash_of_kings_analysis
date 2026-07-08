--盲盒活动 一键端盒 结果界面
local BlindBoxResultView = class("BlindBoxResultView", PopupBaseView)
local WIDTH = 158
local HEIGHT = 190
local LINENUM = 3
function BlindBoxResultView:create(type,resultData)
    local view = BlindBoxResultView.new()
     Drequire("game.activity.BlindBox.BlindBoxResultView_ui"):create(view, 0)
    if view:initView(type,resultData) then return view end
end

function BlindBoxResultView:ctor()
    self.ctrl = require("game.activity.BlindBox.BlindBoxCtl").getInstance()

end


function BlindBoxResultView:initView(type,resultData)
    self.type = type
    if type ==  BOX_OPEN_TYPE.ONE_GUESS then
        self.rewardData = {{rewardId = resultData.rewardId}}
    elseif type ==  BOX_OPEN_TYPE.ONE then
        local itemId = resultData.rewardArr[1].value.itemId
        self.rewardData = {itemId}
        self.isHaveSpecial = self.ctrl:isSpecial(itemId)
    else
        self.rewardData ,self.specialIds = self.ctrl:getResultCommonSpecial(resultData.rewardArr)
        self.isHaveSpecial = not table.isNilOrEmpty(self.specialIds)
    end
   
    self:setDescText(type,resultData)
  
    if type == BOX_OPEN_TYPE.ALL then
        self:showItems()
        self:showSpecialItem()
    elseif type == BOX_OPEN_TYPE.ONE then
        self:setOneAction()
    else
        self:showItems()
    end
    return true
end
--设置描述
function BlindBoxResultView:setDescText(type,resultData)
    local upTxt = ""
    local guessTxt1 = ""
    local guessTxt2 = ""
    local btnTxt = ""
    if type == BOX_OPEN_TYPE.ALL then
        --9461746=未抽中隐藏款
        --9461748=恭喜您抽中隐藏款
        upTxt = self.isHaveSpecial and "9461748" or "9461746"--"没有抽中隐藏款"
        btnTxt = "9461747"
    elseif type == BOX_OPEN_TYPE.ONE then
        guessTxt1 = getLang("9461756",resultData.quizNum or 0)--9461756=本次共有{0}人参与竞猜
        btnTxt = "9461757"--9461757=继续抽盲盒
        upTxt = "9461755" --9461755=恭喜您抽中
        if self.isHaveSpecial then
          
            local showText = string.format("<s 18><c 00ff00ff><h%s@1>", getLang("9461795"))
            local label = IFHyperlinkText:call("create", showText,cc.size(470, 0), true, false)
            label:setAnchorPoint(ccp(0.5,0))
            self.ui.m_nodeShare:addChild( label)
            local function onRegisterLink() self:onClickShare() end
            local handlerlink = self:registerHandler(onRegisterLink)
            label:call("SetHyperlinkTextClickLuaCallback", handlerlink)
        end

    elseif  type == BOX_OPEN_TYPE.ONE_GUESS then
       
        btnTxt = "9461761"--9461761=参与抽盲盒
        guessTxt1 = resultData.quizSuccess == "0" and getLang("9461760") or getLang("9461762")--9461760=本次您未猜中 9461762=恭喜您猜中/n奖励已发放到邮件
        upTxt = ""
    end
    self.ui.m_tipDi:setVisible(upTxt ~= "")
    self.ui.m_lbTip:setString(getLang(upTxt))
    self.ui.m_lbGuess1:setString(guessTxt1)
   
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAgain, getLang(btnTxt))
end
--一键端盒 特殊款动画 
function BlindBoxResultView:showSpecialItem()
    --是否有特殊隐藏款
    if not self.isHaveSpecial then
        return
    end
    --弹出特殊展示
    local itemId = self.specialIds[1]
      --特殊款弹出
    local callFunc = cc.CallFunc:create(function ()
        self.ui.m_nodeCommon:setVisible(false)
        self.ui.m_nodeSpecial:setVisible(true)
        self.ctrl:setCellUI({uiName = self.ui.m_lbName,uiSpine = self.ui.m_nodeAvatar},itemId)
        local effect = self.ctrl:getAvatarBuffContent(itemId)
        self.ui.m_lbEffect:setString(effect)
        self:setAni("BlindBoxFazhen",self.ui.m_nodeAniSpecial,"fazhen_idle")
    end)
      
    --特殊款弹出后 自动放到普通款列表末尾
    local callFunc1 = cc.CallFunc:create(function ()
        self.ui.m_nodeCommon:setVisible(true)
        self.ui.m_nodeSpecial:setVisible(false)
        local item = Drequire("game.activity.BlindBox.BlindBoxAvatarCell"):create()
        item:refreshItem(itemId)
        local index = #self.rewardData 
		local x = math.floor(index % LINENUM) * WIDTH
		local y = math.floor(index / LINENUM) * -HEIGHT
		item:setPosition(ccp(x, y))
        item:showAnim(index + 1, 0)
        
		self.ui.m_nodeItems:addChild(item)
           
    end)
      self.ui.m_nodeAvatar:stopAllActions()
      self.ui.m_nodeAvatar:runAction(cc.Sequence:create(cc.DelayTime:create(0.3*#self.rewardData),callFunc,
          cc.EaseExponentialOut:create(cc.ScaleTo:create(0.5, 1)),cc.DelayTime:create(2),callFunc1
      ))
end
function BlindBoxResultView:showItems()
    self.ui.m_nodeItems:removeAllChildren()
    local size = sizen(self.rewardData)
    if size== 0 then return end
    self.ui.m_nodeSpecial:setVisible(false)
    self.ui.m_nodeCommon:setVisible(true)
    local index = -1
    for i,v in ipairs(self.rewardData) do
        local item = Drequire("game.activity.BlindBox.BlindBoxAvatarCell"):create()
        if v.rewardId then
            item:refreshCell(v)
        else
            item:refreshItem(v)
        end
        index = index + 1
		local x = math.floor(index % LINENUM) * WIDTH 
		local y = math.floor(index / LINENUM) * -HEIGHT
		item:setPosition(ccp(x, y))
       
        item:showAnim(size, index)
        
		self.ui.m_nodeItems:addChild(item)
        if size == 1 and self.type ==  BOX_OPEN_TYPE.ONE then
            item:setAnchorPoint(0.5,0)
            item:setPosition(ccp(241, -230))
            item:setScale(1.2)
            self:setAni("BlindBoxFazhen",self.ui.m_nodeAniCommon,"fazhen_idle")
         end
    end

end

function BlindBoxResultView:onClickBtnAgain()
    self:onClickClose()
end

function BlindBoxResultView:onClickClose()
    if  self.type == BOX_OPEN_TYPE.ONE_GUESS then
        PopupViewController:call("removeAllPopupView")
        --打开盲盒界面
        self.ctrl:showPopView()
        return 
    end
    PopupViewController:call("removePopupView", self)
 end
function BlindBoxResultView:onClickRank()
    PopupViewController:call("removePopupView", self)
    local view = nil
    if self.m_theme then
        view = Drequire("game.activity.BlindBox.BlindBoxRankView"):createWithTheme(self.m_theme)
    else
        view = Drequire("game.activity.BlindBox.BlindBoxRankView"):create()
    end
    PopupViewController:addPopupInView(view)
end
function BlindBoxResultView:onClickAtlas()
    PopupViewController:call("removePopupView", self)
    if self.m_theme then
        self.ctrl:showAtlasViewTheme(self.m_theme)
    else
        self.ctrl:showAtlasView()
    end
end
function BlindBoxResultView:onClickShare()
    self.ctrl:shareToChat("BLIND_BOX_SHARE_SPECIAL",{dialog = "9461793"})
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("4100027"))
end

function BlindBoxResultView:onEnter()
   
 end

function BlindBoxResultView:onExit()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry= nil
    end
   
end

function BlindBoxResultView:setAni(spineName,parent,aniName,isRepeat)
    --添加动画
  
    if not  self[spineName] then
        self[spineName] =  utils.createSpine( spineName)
        if  self[spineName] then
            parent:addChild( self[spineName])
        end
    end
    if self[spineName] then
        if isRepeat == nil then 
            isRepeat = true
        end
        self[spineName]:setAnimation(0, aniName, isRepeat)
    end
end

--设置单抽动画
function BlindBoxResultView:setOneAction()
    self:setUIVisible(false)
    self.ui.m_nodeAni:setVisible(true)
    self.ui.m_oneBoxAni:setVisible(true)
    local name = 'BlindBox'
    if self.m_theme then
        name = 'BlindBox_'..self.m_theme
    end   
    self:setAni(name,self.ui.m_nodeAni,"box_idle_big")
    self.ctrl:setQipao(self.ui.m_lbText,self.ui.m_qipaoSpr,getLang("9461801"))
    --蹦出外显
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
  
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:jumpPic()
                end, 2, false))
    
    self:jumpPic()
    --延时5s后出结果
    local function playResult ()
        self:setAni(name,self.ui.m_nodeAni,"box_open",false)
        self.ui.m_oneBoxAni:setVisible(false)
        self:setUIVisible(true)
        self:showItems()
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
	end
	runTimeDelayFunc(self, playResult, 5)
    
end
function BlindBoxResultView:jumpPic()
    self.ui.m_nodeJump:removeAllChildren()
    local count = 3
    local sprs = {}
    local posx= {-50,0,50}
    local rotate= {-30,0,30}
    for i=1,count do
         local idx = math.random(1,#self.ctrl.commonPool)
         local rewardId = self.ctrl.commonPool[idx].rewardId
         local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
         local rewardData = arrayToLuaTable(reward)
         if not table.isNilOrEmpty(rewardData) then
             local reward = rewardData[1]
             local iconName = CCCommonUtilsForLua:getPropByIdGroup("goods", reward.value.id, "icon")..".png"
             local iconSpr =  CCLoadSprite:createSprite(iconName)
             iconSpr:setAnchorPoint(0.5,0)
             table.insert(sprs,iconSpr)
             self.ui.m_nodeJump:addChild(iconSpr)
             local size = iconSpr:getContentSize()
             iconSpr:setPositionX(posx[i])
             iconSpr:setRotation(rotate[i])
         end
    end  
    
    for i,spr in ipairs(sprs) do
        spr:setScale(0.1)
        local scale =  cc.EaseExponentialOut:create(cc.ScaleTo:create(0.5,1.2))
        local callBack = cc.CallFunc:create(function()
            spr:setVisible(false)
        end)
        spr:stopAllActions()
        spr:runAction(cc.Sequence:create(scale,callBack))
    end
end
function BlindBoxResultView:setUIVisible(is)
    self.ui.m_nodeTop:setVisible(is)
    self.ui.m_nodeTop:setVisible(is)
    self.ui.m_btnRank:setVisible(is)
    self.ui.m_btnAtlas:setVisible(is)
    self.ui.m_closeBtn:setVisible(is)
end
function BlindBoxResultView:onClickBox()
    self.ui.m_nodeQipao:setVisible(false)
    self.ui.m_btnBox:setEnabled(false)
    runTimeDelayFunc(self, function ()
        self.ui.m_btnBox:setEnabled(true)
    end, 0.5)
    self:setAni("BlindBoxHeart",self.ui.m_nodeHeart,"animation",false)
   
end

function BlindBoxResultView:createWithTheme(theme, type,resultData)
	local view = BlindBoxResultView.new()
	Drequire("game.activity.BlindBox.BlindBoxResultNewView_ui"):create(view, 0)
    if view:initNodeWithTheme(theme, type,resultData) then return view end
end
function BlindBoxResultView:initNodeWithTheme(theme, type,resultData)
    self.m_theme = theme
    self:setStyle(theme)
    self:initView(type,resultData)
    return true
end
function BlindBoxResultView:setStyle(theme)
	local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("BlindBox_main_tujian_bg_"..theme..".png")
	if not frame  then
		self.ui.m_spBg:setVisible(false)
		for i=1,2 do
			self.ui["m_spOldBg"..i]:setVisible(true)
		end
		return
	end
	self.ui.m_spBg:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_tujian_bg_"..theme..".png"))
	for i=1,2 do
		self.ui["m_spScoreLight"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_score_light_"..theme..".png"))
	end
    self.ui.m_btnRank:setVisible(true)
end

return BlindBoxResultView
