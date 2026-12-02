# Transfer repository ownership

The project uses the CODLIVO brand while the initial repository is hosted by a personal account. The intended destination is `codlivo/codlivo-snake` after the CODLIVO organization's GitHub access is reinstated.

1. Confirm that GitHub has reinstated the destination organization, its owners can receive the repository, and the `codlivo-snake` name is available there.
2. Check the destination's Actions policy and access to repository management, branches, tags, and release publishing. Confirm that the destination will allow the native release workflow to run and its publish job to write release assets.
3. From the current repository's **Settings → General → Danger Zone**, choose **Transfer ownership**. Select `codlivo` as the new owner and complete the confirmation and any acceptance required by GitHub. [GitHub transfer instructions](https://docs.github.com/en/repositories/creating-and-managing-repositories/transferring-a-repository)
4. Verify the new canonical URL, public visibility, `main` default branch, and repository description. Check issues, pull requests, tags, releases, and any repository settings that depend on owner or organization policy.
5. Confirm repository Actions workflows and Android signing secrets are usable at the new location. Keep the same production signing key for update compatibility.
6. Update local remotes and any external links under your control. The application repository URL is supplied from the current repository context in future builds. Use the transfer redirect for older package links where GitHub maintains it.

```sh
git remote set-url origin https://github.com/codlivo/codlivo-snake.git
git remote -v
```

Avoid reusing the old repository name so that GitHub can continue redirecting existing links.
