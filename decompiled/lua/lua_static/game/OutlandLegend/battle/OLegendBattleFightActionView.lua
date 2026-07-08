
--胜率评估UI

local OLegendBattleFightActionView = class("OLegendBattleFightActionView",PopupBaseView)
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()


function OLegendBattleFightActionView:create(params,actionNum)

    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")

    local view = OLegendBattleFightActionView.new()
    Drequire("game.OutlandLegend.battle.OLegendBattleFightActionView_ui"):create(view, 0)
	if view:initView(params,actionNum) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function OLegendBattleFightActionView:ctor(params)
  
 
end


function OLegendBattleFightActionView:onPlayerAction(spineName,callback)
     

	local function playResult(event)
	 		self:playResult(event,callback)
 	end
	self:changeAnimationScene(playResult)


end

function OLegendBattleFightActionView:changeAnimationScene(callback)
	
	local sprite = CCLoadSprite:createSprite("OutlandLegend_AtkBg.png")
	sprite:setAnchorPoint(ccp(0.5,1))
	sprite:setOpacity(0)
	self.ui.m_pNodeSpine:addChild(sprite)
	local _rightSeq = cc.Sequence:create(
		cc.DelayTime:create(0.2),
		cc.FadeIn:create(0.8),
		cc.CallFunc:create(callback)
	)
	sprite:runAction(_rightSeq)
end 


function OLegendBattleFightActionView:shakeScreen(node, shakeTime, shakeAmplitude)
    local function shakeAction()
        local sequence = {}
        local duration = shakeTime / 10
        local xOffset, yOffset

        for i = 1, 10 do
            xOffset = math.random(-shakeAmplitude, shakeAmplitude)
            yOffset = math.random(-shakeAmplitude, shakeAmplitude)

            local moveBy = cc.MoveBy:create(duration, cc.p(xOffset, yOffset))
            table.insert(sequence, moveBy)

            local moveBack = cc.MoveBy:create(duration, cc.p(-xOffset, -yOffset))
            table.insert(sequence, moveBack)
        end

        local action = cc.Sequence:create(unpack(sequence))
        return action
    end

    node:runAction(shakeAction())
end
function OLegendBattleFightActionView:playResult(event,callback)
	if not event  then
		return
	end


	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. "sk_oLegendBattle_attack"..OL_BattleController.mFightEffect.powerType..".json"
	local atlas = rootPath .. "sk_oLegendBattle_attack"..OL_BattleController.mFightEffect.powerType..".atlas"

	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then
			animationObj:setAnimation(0, "animation", true)
			self.ui.m_pNodeSpine:addChild(animationObj)
			animationObj:setZOrder(10)
			animationObj:setPositionY(-600)
			local function spineEventComplete(event)
			--	self.ui.m_pControlButton86:setEnabled(false)
				self.ui.m_pNodeSpine:stopAllActions()
				self.ui.m_pNodeSpine:removeAllChildren()
				if callback then 
					callback()
				end 
			end
			local playCounts = 1
			local shakeArr = {{0.2, 50}, {0.3, 60}, {0.2, 40},{0,0},{0.2, 50}}
			local function shock(event)
				local ani_name = event.eventData.name
				if ani_name ~= "attack"..tostring(playCounts) then
					return
				end
				local palyValue = shakeArr[playCounts]
				if palyValue then
					playCounts = playCounts + 1
					self:shakeScreen(self.ui.m_pNodeSpine, palyValue[1], palyValue[2])
				end
			end
			animationObj:setTimeScale(0.8)
			animationObj:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
			animationObj:registerSpineEventHandler(function(event) shock(event) end, spEventType.SP_ANIMATION_EVENT)
		end 
	end 
end 



function OLegendBattleFightActionView:spineEventHandler(event)
	
	local ani_name = event.eventData.name
	if ani_name == "attack" then
	   local sprite =   CCLoadSprite:createSprite("card_oLegend_enemy_1002.png")
	   sprite:setZOrder(1)
	   self.ui.m_pNodeSpine:addChild(sprite)
	end

end
--miniMap
function OLegendBattleFightActionView:initView(params,actionNum)
    
    self.fightResult  = params  
	self.actionNum = actionNum or 1
   return true
end


function OLegendBattleFightActionView:onEnter()
    local function callback()
	  
      if self.actionNum ~= #self.fightResult then 
		LuaController:flyHint("", "", getLang("52903582",#self.fightResult))   --跨
	  end 
      self:stopAllActions()
      self:call("closeSelf")
    end 
    self:onPlayerAction("",callback)
end 

function OLegendBattleFightActionView:onExit()
    local view =  Drequire("game.OutlandLegend.battle.OLegendBattleSettlementView"):create(self.fightResult)
	 	PopupViewController:addPopupView(view)
end 
return OLegendBattleFightActionView