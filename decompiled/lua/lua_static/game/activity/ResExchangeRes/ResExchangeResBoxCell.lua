local ResExchangeResBoxCell = class("ResExchangeResBoxCell",
    function()
        return cc.Layer:create()
    end
)
ResExchangeResBoxCell.__index = ResExchangeResBoxCell
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
function ResExchangeResBoxCell:create(idx)
    local ret = ResExchangeResBoxCell.new()
    Drequire("game.activity.ResExchangeRes.ResExchangeResBoxCell_ui"):create(ret)

    return ret
end

function ResExchangeResBoxCell:refreshCell(info , idx)
	-- dump(info, "ResExchangeResBoxCell:refreshCell is: ")
    self.m_info = info
    local data = info.data
    if data.type == 1 then
        local text = getLang("164335", math.floor(data.stageValue/3600))
        self.ui.m_numLabel:setString(text)
    else
        self.ui.m_numLabel:setString(data.stageValue)
    end

    local progressWidth = 100
    local progressHeight = 25
    local curWidth = 0
    if data.sumNum >= data.stageValue then
    	-- 已满
    	curWidth = 120
    elseif data.sumNum > data.preStageValue then
    	-- 有进度但未满
    	curWidth = (data.sumNum - data.preStageValue)/(data.stageValue - data.preStageValue) * progressWidth
    else
    	curWidth = 0
    end

    if curWidth > 0 then
    	self.ui.m_progress:setVisible(true)
    	self.ui.m_progress:setContentSize(cc.size(curWidth, progressHeight))
    else
    	self.ui.m_progress:setVisible(false)
    end
    self.ui.m_particleNode:removeAllChildren()
    if data.getAward == 0 then
        self.ui.m_closeBox:setVisible(true)
        self.ui.m_openBox:setVisible(false)
    elseif data.getAward == 1 then
        -- 可领奖
        self.ui.m_closeBox:setVisible(true)
        self.ui.m_openBox:setVisible(false)
        local par1 = ParticleController:call("createParticle", "Rose_3")
        self.ui.m_particleNode:addChild(par1)
        local par2 = ParticleController:call("createParticle", "VIPGlow_3")
        self.ui.m_particleNode:addChild(par2)
    else
        self.ui.m_closeBox:setVisible(false)
        self.ui.m_openBox:setVisible(true)
    end
end

return ResExchangeResBoxCell



