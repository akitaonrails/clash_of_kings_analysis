--[[
    先祖战场主界面积分等位单元格
    2018.7.23   Awen
]]

local AncestralTrialScoreCell = class("AncestralTrialScoreCell", 
	function ( )
		return cc.TableViewCell:create()
	end
)
AncestralTrialScoreCell.__index = AncestralTrialScoreCell

function AncestralTrialScoreCell.create( score, preScore, icon )
    local view = AncestralTrialScoreCell.new()
    Drequire("game.Battlefield.AncestralTrialScoreCell_ui"):create(view, 0)
	view:initView(score, preScore, icon)
	return view
end

function AncestralTrialScoreCell:initView( score, preScore, icon )
    self.v_score = tonumber(score) or 0
    self.v_preScore = tonumber(preScore) or 0
    self.v_maxProcessScaleX = self.ui.m_process:getScaleX()

    -- 图标
    self.v_icon = CCLoadSprite:createSprite(icon..'.png')
    if self.v_icon then
        CCCommonUtilsForLua:call('setSpriteMaxSize', self.v_icon, 45, false)
        self.ui.m_nodeIcon:addChild(self.v_icon)
    end

    CCCommonUtilsForLua:call("setButtonSwallowsTouches", self.ui.m_btn, false)
    self:refresh()
end

function AncestralTrialScoreCell:refresh()
    -- 计算进度值
    local _process = 0
    local _selfScore = BattlefieldController.getInstance().v_ancestralSelfScore
    if _selfScore >= self.v_score then
        _process = 1
    elseif _selfScore > self.v_preScore then
        _process = (_selfScore - self.v_preScore) / (self.v_score - self.v_preScore)
        _process = math.min(_process, 1)
    end
    self.ui.m_process:setScaleX(_process * self.v_maxProcessScaleX)
    Dprint('AncestralTrialScoreCell:refresh',_selfScore,_process,self.v_score,self.v_preScore)

    if _process < 1 then
        CCCommonUtilsForLua:call("setSpriteGray", self.v_icon, true)
        self.ui.m_labelNum:setColor(cc.c3b(255,255,255))
        self.ui.m_nodeParticle:removeAllChildren()
    else
        CCCommonUtilsForLua:call("setSpriteGray", self.v_icon, false)
        self.ui.m_labelNum:setColor(cc.c3b(124,187,148))

        -- 加粒子效果
        if self.ui.m_nodeParticle:getChildrenCount() == 0 then
            local _path = cc.FileUtils:getInstance():getWritablePath() .. "dresource/BattlefieldAnim/zhnangchang_uifx.plist"
            local _particle = ParticleController:call("createParticleForLua", _path)
            if _particle then
                _particle:setScale(1.15)
                self.ui.m_nodeParticle:addChild(_particle)
            end
        end
    end
    self.ui.m_labelNum:setString(string.format('%dK',self.v_score / 1000))
end

-- 获取单元格宽度
function AncestralTrialScoreCell:getWidth()
    return self.ui.m_root:getContentSize().width
end

function AncestralTrialScoreCell:onEnter()
    Dprint('AncestralTrialScoreCell:onEnter')
	registerScriptObserver(self, self.refresh, 'AncestralTrialScoreCell:refresh')
end

function AncestralTrialScoreCell:onExit()
    Dprint('AncestralTrialScoreCell:onExit')
	unregisterScriptObserver(self, 'AncestralTrialScoreCell:refresh')
end

return AncestralTrialScoreCell