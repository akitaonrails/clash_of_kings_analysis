local RewardTblCell = class("RewardTblCell ",
	function ( )
		return cc.TableViewCell:create()
	end
)

RewardTblCell.__index = RewardTblCell
function RewardTblCell:create()
    local cell = RewardTblCell.new()
    Drequire("game.activity.toNewServer.ReturnOfKing_V2.RewardTblCell_ui"):create(cell, 0)
    if cell:initCell() then
    	return cell
    end
end

function RewardTblCell:initCell( )
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
    
	--有动态资源，替换高清图
	if DynamicResourceController2:call("checkDynamicResource", "king_return_face") == true then		
		local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_gold_new.png")
		if frame then
			self.ui.m_iconGold:setSpriteFrame(frame)
        end
	end
	return true
end

function RewardTblCell:refreshCell(info, idx)
    -- dump(idx,"hxq idx is")
    dump(info,"hxq info is")
    self.params = info
    self.title = info.title
    self.showGold = info.gold
    self.picture = info.picture

    if self.title then    
    	self.ui.m_tips:setString(getLang(self.title))
    end
    if self.showGold then
    	self.ui.m_getGoldNumText:setString(CC_CMDITOA(tostring(self.showGold)))
    else
    	self.ui.m_baseInfoNode:setVisible(false)
    end

    if self.picture then
    	self:setSprite()
    end
    self:setPaticleSpr()
end

function RewardTblCell:setPaticleSpr(  )    
    local filePath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = filePath .. "skinparticle/gold_flash_light.json"
    local atlas = filePath .. "sk_gold_flash_light.atlas"       
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then
            self.ui.m_particleNode:removeAllChildren()
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, "dj", true)
            animationObj:setContentSize(cc.size(300, 600))
            animationObj:setPosition(ccp(5,-55))
            self.ui.m_tips2Label:setVisible(false)
            local label = CCLabelIF:call("create","")
            label:call("setString",getLang("115018"))
            label:call("setFontSize",32)
            label:setRotation(-45)
            label:setColor(cc.c3b(255,237,55))
            label:setPosition(ccp(-10,20))
            self.ui.m_particleNode:addChild(animationObj)
            self.ui.m_particleNode:addChild(label)                 
        end
    end

end

function RewardTblCell:setSprite( )
	local popImg = self.picture
    dump(popImg,"hxq popImg is")
    -- 背景图
    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    local curLanguage = LocalController:call("getLanguageFileName")
    if curLanguage == "zh_CN" then
        curLanguage = "CN"
    elseif curLanguage == "zh_TW" then
        curLanguage = "TW"
    else
        curLanguage = string.upper(curLanguage)
    end

    local frame
    if curLanguage then
        local cfg_file = self.rootPath .. "/resources/"..popImg.."_localize.lua"
        local localizeList = nil
        if cc.FileUtils:getInstance():isFileExist(cfg_file) then    
            localizeList = require("resources/"..popImg.."_localize.lua")
        end
        if localizeList then
            if localizeList[curLanguage] then
                loadLuaResource(self.rootPath .. "/resources/"..popImg.."_localize".. localizeList[curLanguage] ..".plist")
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_localize"..localizeList[curLanguage]..".png")
            end
        else
            loadLuaResource(self.rootPath .. "/resources/"..popImg.."_localize.plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.jpg")
            if frame == nil then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.png")
            end
        end
    end
    --IOS
    if isIOS() then
        if not frame then
            --LiBao_wenmingjiejing_CN_view_v4
            loadLuaResource(self.rootPath .. "/resources/"..popImg.."_"..curLanguage..".plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.jpg");
            if nil == frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.png");
            end
        end
        if not frame then
            loadLuaResource(self.rootPath .. "/resources/"..popImg.."_default.plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_default_view_v4.jpg");
            if nil == frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_default_view_v4.png");
            end
        end
    end

    --Android
    if isAndroid() then
        if not frame then
            --LiBao_wenmingjiejing_CN_view_v4
            loadLuaResource(self.rootPath .. "/resources/"..popImg.."_"..curLanguage.."_a.plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_a_view_v4.jpg");
            if nil == frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_a_view_v4.png");
            end
        end
        if not frame then
            loadLuaResource(self.rootPath .. "/resources/"..popImg.."_default_a.plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_default_a_view_v4.jpg");
            if nil == frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_default_a_view_v4.png");
            end
        end
    end

    if not frame then
        loadLuaResource(self.rootPath .. "/resources/"..popImg.."_localize.plist")
        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.jpg");
        if nil == frame then
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.png");
        end
    end

    if not frame then
        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("lbv4_morentu.png")
    end

    if not frame then
        -- 再为空取默认图片
        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_morentu.png")
    end

    self.ui.m_titleSpr:setSpriteFrame(frame)
end

function RewardTblCell:onTouchBegan( x,y )
	self.m_touchPos = ccp(x, y)
	if not self:isVisible(true) then
		return false
	end
    if isTouchInside(self.ui.m_touchNode, x, y) then
    	self.m_isMove = false
    	return true
    end
    return false

end

function RewardTblCell:onTouchMoved( x,y )
	if isTouchInside(self.ui.m_touchNode, x, y) then
		local dis = math.abs(self.m_touchPos.y - y)
		if dis > 30 then
    		self.m_isMove = true
    	end
    end
end

function RewardTblCell:onTouchEnded( x,y )
	-- body
	if self.m_isMove == false and isTouchInside(self.ui.m_touchNode, x, y) then		
		local view = Drequire("game.activity.toNewServer.ReturnOfKing_V2.KingReturnLiBaoShowView"):create(self.params)
		PopupViewController:addPopupView(view)		
	end

end

return RewardTblCell