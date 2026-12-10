<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0"
     xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
    <channel>
        <title>{{ site.github.project_title | xml_escape }}</title>
        <language>en</language>

        {% assign flag = '<!--' %}

        {% for release in site.github.releases %}
            {% unless release.draft and page.release_only %}
                {% if release.body contains flag %}
                    {% assign body = release.body | split: flag %}

                    {% if body.size == 3 %}
                        <item>
                            <title>{{ release.name | xml_escape }}</title>
                            <pubDate>{{ release.published_at | date_to_rfc822 }}</pubDate>

                            {% if release.prerelease %}
                                <sparkle:channel>beta</sparkle:channel>
                            {% endif %}

                            <description xml:lang="en"><![CDATA[{{ body[0] | strip | markdownify | replace: ']]>', ']]]]><![CDATA[>' }}]]></description>
                            <description xml:lang="zh"><![CDATA[{{ body[1] | strip | markdownify | replace: ']]>', ']]]]><![CDATA[>' }}]]></description>

                            {{ body[2] | strip }}
                        </item>
                    {% endif %}
                {% endif %}
            {% endunless %}
        {% endfor %}
    </channel>
</rss>
