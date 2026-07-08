

local MiniGameDebugView = class("MiniGameDebugView", function() return PopupBaseView:create() end)


function MiniGameDebugView:create()
    local view = MiniGameDebugView.new()
    Drequire("game.minigame.MiniGameView_ui"):create(view, 0)
    if view:initView() then return view end
end

function MiniGameDebugView:initView()
    local config = luaXmlController:getGroupByKey('luaxml_minigame')
    local curY = 30
    for _, v in pairs(config) do
        local gameId = v.id
        dump(v)
        local btn = self:createButton(getLang(v.name),function (  )
            local view = Drequire("game.minigame.MiniGameView"):create(gameId)
            PopupViewController:addPopupInView(view)
        end)
        btn:setPosition(ccp(350,curY))
        self:addChild(btn)
        curY = curY + 50
    end
    return true
end

function MiniGameDebugView:createButton(title,func)
    local btn = cc.ControlButton:create(title, "Helvetica", 18)
	btn:setPreferredSize(cc.size(100, 30))
	btn:setAnchorPoint(cc.p(0.5, 0.5))
	CCCommonUtilsForLua:call("setButtonSprite", btn, "BTN_huanganniu.png")

	local function onSure( ... )
        if func then
            func()
        end
	end
	btn:addHandleOfControlEvent(onSure, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
	return btn
end

return MiniGameDebugView