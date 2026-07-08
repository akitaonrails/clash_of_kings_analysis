--@Description: 
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-07 10:48:48

local PosterPageCell = class("PosterPageCell",
	function()
		return CCTableViewCell:new()
	end
)

function PosterPageCell:create(info,listSize)
	local cell = PosterPageCell.new(info,listSize)
	return cell
end

function PosterPageCell:ctor(info,listSize)
    self.controller = require("game.blog.PosterViewController"):getInstance()
    self.cellSize = listSize
    self.language = LocalController:call("getLanguageFileName")
    self:setData(info)   
end

function PosterPageCell:setData(info)
    self.controller:checkAndLoadRes(info.id,true)
    self:removeChildByTag(1)
    local node = cc.Node:create()
    node:setTag(1)
    self:addChild(node)

    --addBG
    local spr = CCLoadSprite:createSprite(info.fileName.."_ad1_new.png")
    spr:setAnchorPoint(CCPoint(0.5,0.5))
    spr:setPosition(ccp(self.cellSize.width/2,self.cellSize.height/2))   
    node:addChild(spr)

--@region 添加图上各种元素
--[[
    --addLOGO
    if not string.find(info.language,self.language) then
        self.language = "en" --默认logo
    end

    local function addLogoSpr(sprName,x,y,scale)
        scale = scale == 0 and 1 or scale
        local logoSpr = CCLoadSprite:createSprite(sprName)
        logoSpr:setPosition(ccp(self.cellSize.width/2 + x,self.cellSize.height/2 + y))
        logoSpr:setScale(scale)
        node:addChild(logoSpr)
    end

    -- lanuage="en;sprName1,x,y,scale;sprName2,x,y,scale;...|"
    -- sprName1:命名规范：en为例，33900002_logo_en_sprName1.png 33900002_logo_en_sprName2.png
    local languageTbl = string.splitNSep(info.language,"|;")
    local logoTbl = {}
    for k,v in pairs(languageTbl) do
        if v[1] and v[1] == self.language then
            logoTbl = v
            break
        end
    end

    --从第二个开始，第一个元素是语言
    for i=2,#logoTbl do
        local logoProps = string.split(logoTbl[i],",")
        local logoSprName = table.concat({info.id,"_logo_",self.language,"_",logoProps[1],".png"})
        addLogoSpr(logoSprName,atoi(logoProps[2]),atoi(logoProps[3]),atoi(logoProps[4]))
    end --]]  
--@endregion 

end

return PosterPageCell